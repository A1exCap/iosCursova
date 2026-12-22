import Foundation
import UserNotifications

/// Стан дозволу користувача на надсилання локальних сповіщень.
enum NotificationPermissionState: Equatable {
    case notDetermined
    case authorized
    case denied

    /// Зрозумілий опис поточного статусу для відображення в інтерфейсі.
    var title: String {
        switch self {
        case .notDetermined:
            return "Дозвіл ще не запитано"
        case .authorized:
            return "Сповіщення дозволено"
        case .denied:
            return "Сповіщення заборонено"
        }
    }

    var systemIcon: String {
        switch self {
        case .notDetermined:
            return "bell.badge"
        case .authorized:
            return "bell.badge.fill"
        case .denied:
            return "bell.slash.fill"
        }
    }
}

/// Конфігурація таймера періодичних локальних сповіщень.
/// Демонструє безпечну роботу з опціональними полями (`customNote`, `recommendedTrackTitle`).
struct ReminderTimerConfiguration: Codable {
    var intervalMinutes: Int
    var isTimerActive: Bool
    var customNote: String?
    var recommendedTrackTitle: String?

    /// Формує текст тіла сповіщення з урахуванням опціональних значень.
    func resolvedNotificationBody() -> String {
        if let note = customNote?.trimmingCharacters(in: .whitespacesAndNewlines), !note.isEmpty {
            if let track = recommendedTrackTitle, !track.isEmpty {
                return "\(note) • Рекомендований трек: \(track)"
            }
            return note
        }

        if let track = recommendedTrackTitle, !track.isEmpty {
            return "Час послухати обраний трек у Spotify Explorer: «\(track)»."
        }

        return "Час зробити музичну паузу та переглянути добірку в Spotify Explorer!"
    }
}
