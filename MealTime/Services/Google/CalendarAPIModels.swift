import Foundation

struct CalendarListResponse: Decodable {
    let items: [CalendarListEntry]?
}

struct CalendarListEntry: Decodable, Identifiable {
    let id: String
    let summary: String?
    let accessRole: String?
}

struct CalendarResource: Codable {
    var summary: String
}

struct CalendarAclListResponse: Decodable {
    let items: [CalendarAclRule]?
    let nextPageToken: String?
}

struct CalendarAclRule: Decodable {
    let scope: CalendarAclScope?
}

struct CalendarAclScope: Decodable {
    let type: String?
    let value: String?
}

struct CalendarEventListResponse: Decodable {
    let items: [CalendarEventDTO]?
    let nextPageToken: String?
}

struct CalendarEventDTO: Codable {
    let id: String?
    let summary: String?
    let start: EventDateTime?
    let end: EventDateTime?
    let recurrence: [String]?
    let recurringEventId: String?
    let originalStartTime: EventDateTime?
    let attendees: [EventAttendee]?
    let extendedProperties: ExtendedProperties?
    let status: String?
}

struct EventDateTime: Codable {
    let dateTime: String?
    let date: String?
    let timeZone: String?
}

struct EventAttendee: Codable {
    let email: String?
    let displayName: String?
    let responseStatus: String?
    let self_: Bool?

    enum CodingKeys: String, CodingKey {
        case email, displayName, responseStatus
        case self_ = "self"
    }
}

struct ExtendedProperties: Codable {
    let `private`: [String: String]?
}

struct CalendarEventInsertRequest: Encodable {
    var summary: String
    var start: EventDateTime
    var end: EventDateTime
    var recurrence: [String]?
    var attendees: [EventAttendeePatch]?
    var extendedProperties: ExtendedPropertiesPatch?
}

struct ExtendedPropertiesPatch: Encodable {
    var `private`: [String: String]
}

struct EventAttendeePatch: Encodable {
    let email: String
    var responseStatus: String?
}

struct CalendarEventPatchRequest: Encodable {
    var summary: String?
    var start: EventDateTime?
    var end: EventDateTime?
    var recurrence: [String]?
    var attendees: [EventAttendeePatch]?
    var extendedProperties: ExtendedPropertiesPatch?
}

enum CalendarAPIError: LocalizedError {
    case unauthorized
    case http(status: Int, body: String)
    case decoding(Error)
    case missingData
    case notConfigured

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            String.appLocalized("Sign in required.")
        case .http(let status, let body):
            String.appLocalized("Calendar API error (\(status)): \(body)")
        case .decoding(let error):
            String.appLocalized("Invalid response: \(error.localizedDescription)")
        case .missingData:
            String.appLocalized("Missing calendar data.")
        case .notConfigured:
            String.appLocalized("Add GoogleService-Info.plist — see Docs/GCP_SETUP.md")
        }
    }
}
