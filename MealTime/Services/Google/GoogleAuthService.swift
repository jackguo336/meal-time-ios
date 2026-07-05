import Foundation
import GoogleSignIn
import UIKit

@MainActor
final class GoogleAuthService {
    static let shared = GoogleAuthService()

    private let calendarScope = "https://www.googleapis.com/auth/calendar"

    var isSignedIn: Bool { GIDSignIn.sharedInstance.currentUser != nil }

    func configure() async throws {
        guard let clientID = GoogleClientIDLoader.clientID else {
            throw CalendarAPIError.notConfigured
        }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        await restorePreviousSignIn()
    }

    func restorePreviousSignIn() async {
        await withCheckedContinuation { continuation in
            GIDSignIn.sharedInstance.restorePreviousSignIn { user, _ in
                if let email = user?.profile?.email {
                    AppSettings.shared.userEmail = email
                }
                continuation.resume()
            }
        }
    }

    func signIn(presenting viewController: UIViewController) async throws {
        let result = try await GIDSignIn.sharedInstance.signIn(
            withPresenting: viewController,
            hint: nil,
            additionalScopes: [calendarScope]
        )
        AppSettings.shared.userEmail = result.user.profile?.email
        try? KeychainTokenStore.saveRefreshToken(result.user.refreshToken.tokenString)
    }

    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        try? KeychainTokenStore.deleteRefreshToken()
        AppSettings.shared.clearSession()
    }

    func accessToken() async throws -> String {
        guard let user = GIDSignIn.sharedInstance.currentUser else {
            throw CalendarAPIError.unauthorized
        }
        let refreshed = try await user.refreshTokensIfNeeded()
        return refreshed.accessToken.tokenString
    }
}

enum GoogleClientIDLoader {
    static var clientID: String? {
        if let id = Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String,
           !id.isEmpty, !id.hasPrefix("$(") {
            return id
        }
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
           let dict = NSDictionary(contentsOfFile: path),
           let id = dict["CLIENT_ID"] as? String, !id.isEmpty {
            return id
        }
        return nil
    }
}
