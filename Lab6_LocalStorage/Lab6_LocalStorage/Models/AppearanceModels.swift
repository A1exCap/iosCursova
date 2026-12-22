import SwiftUI
import UIKit

// MARK: - Налаштування зовнішнього вигляду (UserDefaults)

/// Варіанти акцентного кольору інтерфейсу додатку.
enum AccentColorOption: String, CaseIterable, Identifiable, Codable {
    case spotifyGreen = "Зелений"
    case oceanBlue = "Синій"
    case royalPurple = "Фіолетовий"
    case sunsetOrange = "Помаранчевий"
    case crimsonRed = "Червоний"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .spotifyGreen:
            return Color(red: 0.11, green: 0.72, blue: 0.33)
        case .oceanBlue:
            return .blue
        case .royalPurple:
            return .purple
        case .sunsetOrange:
            return .orange
        case .crimsonRed:
            return .red
        }
    }
}

/// Варіанти фонової теми та колірної схеми.
enum BackgroundThemeOption: String, CaseIterable, Identifiable, Codable {
    case system = "Системна"
    case mintGlow = "М'ятна"
    case warmCream = "Кремова"
    case darkStudio = "Темна"

    var id: String { rawValue }

    var backgroundColor: Color {
        switch self {
        case .system:
            return Color(uiColor: .systemGroupedBackground)
        case .mintGlow:
            return Color(red: 0.92, green: 0.97, blue: 0.94)
        case .warmCream:
            return Color(red: 0.99, green: 0.96, blue: 0.90)
        case .darkStudio:
            return Color(red: 0.08, green: 0.09, blue: 0.12)
        }
    }

    var cardBackgroundColor: Color {
        switch self {
        case .system:
            return Color(uiColor: .secondarySystemGroupedBackground)
        case .mintGlow, .warmCream:
            return Color.white
        case .darkStudio:
            return Color(red: 0.14, green: 0.15, blue: 0.19)
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .mintGlow, .warmCream:
            return .light
        case .darkStudio:
            return .dark
        }
    }
}

/// Варіанти масштабу шрифту інтерфейсу.
enum FontSizeOption: String, CaseIterable, Identifiable, Codable {
    case compact = "Малий"
    case standard = "Середній"
    case large = "Великий"
    case extraLarge = "Макс."

    var id: String { rawValue }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .compact:
            return .small
        case .standard:
            return .medium
        case .large:
            return .large
        case .extraLarge:
            return .xLarge
        }
    }
}
