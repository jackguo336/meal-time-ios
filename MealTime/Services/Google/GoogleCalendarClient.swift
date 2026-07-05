import Foundation
import os

@MainActor
final class GoogleCalendarClient {
    private let baseURL = "https://www.googleapis.com/calendar/v3"
    private let auth: GoogleAuthService
    private let session: URLSession
    private let logger = Logger(subsystem: "com.jackg.MealTime", category: "GoogleCalendarAPI")

    init(auth: GoogleAuthService? = nil, session: URLSession = .shared) {
        self.auth = auth ?? GoogleAuthService.shared
        self.session = session
    }

    func listWritableCalendars() async throws -> [CalendarListEntry] {
        let response: CalendarListResponse = try await get(path: "/users/me/calendarList")
        return (response.items ?? []).filter { entry in
            guard let role = entry.accessRole else { return false }
            return role == "owner" || role == "writer"
        }
    }

    func createCalendar(summary: String) async throws -> CalendarListEntry {
        let body = CalendarResource(summary: summary)
        let created: CalendarListEntry = try await post(path: "/calendars", body: body)
        return created
    }

    func listCalendarMembers(calendarId: String) async throws -> [CalendarMember] {
        var rules: [CalendarAclRule] = []
        var pageToken: String?
        repeat {
            var query: [URLQueryItem] = [URLQueryItem(name: "maxResults", value: "250")]
            if let pageToken {
                query.append(URLQueryItem(name: "pageToken", value: pageToken))
            }
            let path = "/calendars/\(encoded(calendarId))/acl"
            let response: CalendarAclListResponse = try await get(path: path, query: query)
            rules.append(contentsOf: response.items ?? [])
            pageToken = response.nextPageToken
        } while pageToken != nil

        var seen = Set<String>()
        var members: [CalendarMember] = []
        for rule in rules {
            guard let scope = rule.scope,
                  scope.type == "user",
                  let email = scope.value,
                  !email.isEmpty,
                  isHumanMemberEmail(email) else { continue }
            let key = email.lowercased()
            guard seen.insert(key).inserted else { continue }
            members.append(CalendarMember(email: email, displayName: nil))
        }
        return members
    }

    func listEvents(
        calendarId: String,
        timeMin: Date,
        timeMax: Date,
        singleEvents: Bool,
        timeZone: TimeZone = .current
    ) async throws -> [CalendarEventDTO] {
        var items: [CalendarEventDTO] = []
        var pageToken: String?
        repeat {
            var query: [URLQueryItem] = [
                URLQueryItem(name: "timeMin", value: iso8601(timeMin, timeZone: timeZone)),
                URLQueryItem(name: "timeMax", value: iso8601(timeMax, timeZone: timeZone)),
                URLQueryItem(name: "singleEvents", value: singleEvents ? "true" : "false"),
                URLQueryItem(name: "maxResults", value: "2500")
            ]
            if singleEvents {
                query.append(URLQueryItem(name: "orderBy", value: "startTime"))
            }
            if let pageToken {
                query.append(URLQueryItem(name: "pageToken", value: pageToken))
            }
            let path = "/calendars/\(encoded(calendarId))/events"
            let response: CalendarEventListResponse = try await get(path: path, query: query)
            items.append(contentsOf: response.items ?? [])
            pageToken = response.nextPageToken
        } while pageToken != nil
        return items
    }

    func getEvent(calendarId: String, eventId: String) async throws -> CalendarEventDTO {
        try await get(path: "/calendars/\(encoded(calendarId))/events/\(encoded(eventId))")
    }

    func insertEvent(calendarId: String, body: CalendarEventInsertRequest) async throws -> CalendarEventDTO {
        try await post(path: "/calendars/\(encoded(calendarId))/events", body: body)
    }

    func patchEvent(calendarId: String, eventId: String, body: CalendarEventPatchRequest) async throws -> CalendarEventDTO {
        try await patch(path: "/calendars/\(encoded(calendarId))/events/\(encoded(eventId))", body: body)
    }

    func deleteEvent(calendarId: String, eventId: String) async throws {
        try await delete(path: "/calendars/\(encoded(calendarId))/events/\(encoded(eventId))")
    }

    // MARK: - HTTP

    private func get<T: Decodable>(path: String, query: [URLQueryItem] = []) async throws -> T {
        let data = try await fetch(method: "GET", path: path, query: query, body: Optional<String>.none)
        return try decodeJSON(data)
    }

    private func post<T: Decodable, B: Encodable>(path: String, body: B) async throws -> T {
        let data = try await fetch(method: "POST", path: path, body: body)
        return try decodeJSON(data)
    }

    private func patch<T: Decodable, B: Encodable>(path: String, body: B) async throws -> T {
        let data = try await fetch(method: "PATCH", path: path, body: body)
        return try decodeJSON(data)
    }

    private func delete(path: String) async throws {
        do {
            _ = try await fetch(method: "DELETE", path: path, body: Optional<String>.none)
        } catch CalendarAPIError.http(let status, _) where status == 404 {
            return
        }
    }

    private func fetch<B: Encodable>(
        method: String,
        path: String,
        query: [URLQueryItem] = [],
        body: B? = nil
    ) async throws -> Data {
        let token = try await auth.accessToken()

        var components = URLComponents(string: baseURL + path)!
        if !query.isEmpty { components.queryItems = query }
        var urlRequest = URLRequest(url: components.url!)
        urlRequest.httpMethod = method
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let body {
            urlRequest.httpBody = try JSONEncoder().encode(body)
        }

        do {
            let (data, response) = try await session.data(for: urlRequest)
            let http = response as? HTTPURLResponse
            logResponse(request: urlRequest, httpResponse: http, data: data)

            guard let http else { throw CalendarAPIError.missingData }
            if http.statusCode == 401 { throw CalendarAPIError.unauthorized }
            guard (200...299).contains(http.statusCode) else {
                let bodyText = String(data: data, encoding: .utf8) ?? ""
                throw CalendarAPIError.http(status: http.statusCode, body: bodyText)
            }

            return data
        } catch let error as CalendarAPIError {
            throw error
        } catch {
            logResponse(request: urlRequest, httpResponse: nil, data: nil, error: error)
            throw error
        }
    }

    private func decodeJSON<T: Decodable>(_ data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw CalendarAPIError.decoding(error)
        }
    }

    private func logResponse(
        request: URLRequest,
        httpResponse: HTTPURLResponse?,
        data: Data?,
        error: Error? = nil
    ) {
        let method = request.httpMethod ?? "?"
        let url = request.url?.absoluteString ?? "?"
        let requestBodySize = request.httpBody?.count ?? 0
        logger.debug("→ \(method, privacy: .public) \(url, privacy: .public) body=\(requestBodySize, privacy: .public) bytes")

        if let httpResponse {
            let bodySize = data?.count ?? 0
            logger.debug("← \(httpResponse.statusCode, privacy: .public) body=\(bodySize, privacy: .public) bytes")
        } else if let error {
            logger.debug("← error: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func iso8601(_ date: Date, timeZone: TimeZone) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = timeZone
        return formatter.string(from: date)
    }

    private func encoded(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }

    private static let calendarResourceEmailSuffixes = [
        "@group.calendar.google.com",
        "@resource.calendar.google.com",
    ]

    private func isHumanMemberEmail(_ email: String) -> Bool {
        let lower = email.lowercased()
        return !Self.calendarResourceEmailSuffixes.contains { lower.hasSuffix($0) }
    }
}
