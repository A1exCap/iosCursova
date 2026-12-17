import Foundation

/// Конфігурація для Spotify Web API.
/// Зберігає ключі доступу додатку (Client ID та Client Secret) для OAuth 2.0 Client Credentials Flow.
enum SpotifyConfig {
    static let tokenEndpoint = "https://accounts.spotify.com/api/token"
    static let baseAPIURL = "https://api.spotify.com/v1"

    private static let clientIDKey = "spotify_client_id"
    private static let clientSecretKey = "spotify_client_secret"

    private static let defaultClientID = "850cef84054c427e8cb297556bd2890c"
    private static let defaultClientSecret = "dcad3c077ed54cf091354ea1b6f3b555"

    static var clientID: String {
        get {
            let saved = UserDefaults.standard.string(forKey: clientIDKey)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return saved.isEmpty ? defaultClientID : saved
        }
        set {
            UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: clientIDKey)
        }
    }

    static var clientSecret: String {
        get {
            let saved = UserDefaults.standard.string(forKey: clientSecretKey)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return saved.isEmpty ? defaultClientSecret : saved
        }
        set {
            UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: clientSecretKey)
        }
    }
}
