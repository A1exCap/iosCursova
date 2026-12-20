import Foundation
import SwiftUI

/// Менеджер налаштувань вигляду додатку.
/// Автоматично зберігає вибір користувача в `UserDefaults` і завантажує його при старті додатку.
@MainActor
final class AppearanceSettingsStore: ObservableObject {
    private enum StorageKeys {
        static let accentColor = "lab6_appearance_accent_color"
        static let backgroundTheme = "lab6_appearance_background_theme"
        static let fontSize = "lab6_appearance_font_size"
    }

    private let userDefaults: UserDefaults

    @Published var accentColor: AccentColorOption {
        didSet {
            userDefaults.set(accentColor.rawValue, forKey: StorageKeys.accentColor)
        }
    }

    @Published var backgroundTheme: BackgroundThemeOption {
        didSet {
            userDefaults.set(backgroundTheme.rawValue, forKey: StorageKeys.backgroundTheme)
        }
    }

    @Published var fontSize: FontSizeOption {
        didSet {
            userDefaults.set(fontSize.rawValue, forKey: StorageKeys.fontSize)
        }
    }

    /// При створенні на старті додатку відразу читаємо збережені налаштування з UserDefaults.
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults

        let savedAccentRaw = userDefaults.string(forKey: StorageKeys.accentColor) ?? ""
        self.accentColor = AccentColorOption(rawValue: savedAccentRaw) ?? .spotifyGreen

        let savedThemeRaw = userDefaults.string(forKey: StorageKeys.backgroundTheme) ?? ""
        self.backgroundTheme = BackgroundThemeOption(rawValue: savedThemeRaw) ?? .system

        let savedFontRaw = userDefaults.string(forKey: StorageKeys.fontSize) ?? ""
        self.fontSize = FontSizeOption(rawValue: savedFontRaw) ?? .standard
    }

    /// Скидає налаштування оформлення до початкових значень і очищає відповідні ключі UserDefaults.
    func resetToDefaults() {
        accentColor = .spotifyGreen
        backgroundTheme = .system
        fontSize = .standard

        userDefaults.removeObject(forKey: StorageKeys.accentColor)
        userDefaults.removeObject(forKey: StorageKeys.backgroundTheme)
        userDefaults.removeObject(forKey: StorageKeys.fontSize)
    }
}
