import Foundation

/// Конфігурація для Spotify Web API.
/// Зберігає ключі доступу користувача (Client ID та Client Secret) та налаштування Demo-режиму.
enum SpotifyConfig {
    static let tokenEndpoint = "https://accounts.spotify.com/api/token"
    static let baseAPIURL = "https://api.spotify.com/v1"

    // Ключі для збереження в UserDefaults (налаштовуються через екран Settings у додатку)
    private static let clientIDKey = "spotify_client_id"
    private static let clientSecretKey = "spotify_client_secret"
    private static let demoModeKey = "spotify_use_demo_mode"

    private static let defaultClientID = "850cef84054c427e8cb297556bd2890c"
    private static let defaultClientSecret = "dcad3c077ed54cf091354ea1b6f3b555"

    static var clientID: String {
        get {
            let saved = UserDefaults.standard.string(forKey: clientIDKey) ?? ""
            return saved.isEmpty ? defaultClientID : saved
        }
        set {
            UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: clientIDKey)
        }
    }

    static var clientSecret: String {
        get {
            let saved = UserDefaults.standard.string(forKey: clientSecretKey) ?? ""
            return saved.isEmpty ? defaultClientSecret : saved
        }
        set {
            UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: clientSecretKey)
        }
    }

    /// Якщо ключі не задані, додаток автоматично працює у Demo-режимі на реальному форматі JSON від Spotify
    static var hasCredentials: Bool {
        !clientID.isEmpty && !clientSecret.isEmpty
    }

    static var isDemoModeEnabled: Bool {
        get {
            if !hasCredentials { return true }
            return UserDefaults.standard.bool(forKey: demoModeKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: demoModeKey)
        }
    }
}
