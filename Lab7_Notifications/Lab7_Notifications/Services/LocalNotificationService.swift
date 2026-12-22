import Foundation
import UserNotifications

/// Протокол сервісу роботи із системними локальними нотифікаціями iOS.
protocol LocalNotificationServiceProtocol {
    func configureForegroundPresentation()
    func fetchPermissionState() async -> NotificationPermissionState
    func requestAuthorization() async throws -> Bool
    func scheduleRepeatingReminder(everyMinutes minutes: Int, title: String, body: String) async throws
    func scheduleQuickTestNotification(afterSeconds seconds: TimeInterval, title: String, body: String) async throws
    func cancelRepeatingReminder()
    func hasPendingRepeatingReminder() async -> Bool
}

/// Сервіс управління локальними сповіщеннями через `UNUserNotificationCenter`.
/// Реалізує `UNUserNotificationCenterDelegate`, щоб банери сповіщень показувалися навіть коли додаток відкритий на екрані.
final class LocalNotificationService: NSObject, LocalNotificationServiceProtocol, UNUserNotificationCenterDelegate {
    static let shared = LocalNotificationService()

    static let repeatingRequestIdentifier = "com.student.lab7.repeating_music_timer"
    static let quickTestRequestIdentifier = "com.student.lab7.quick_test_notification"

    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
        super.init()
    }

    /// Налаштовує делегат для показу банерів поверх активного вікна додатку.
    func configureForegroundPresentation() {
        center.delegate = self
    }

    /// Перевіряє поточний системний статус дозволу на локальні сповіщення.
    func fetchPermissionState() async -> NotificationPermissionState {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return .authorized
        case .denied:
            return .denied
        case .notDetermined:
            return .notDetermined
        @unknown default:
            return .notDetermined
        }
    }

    /// Надсилає стандартний системний запит iOS на дозвіл показу сповіщень, звуку та бейджів.
    func requestAuthorization() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// Планує періодичне локальне сповіщення кожні N хвилин (`repeats: true`).
    /// Згідно з вимогами iOS, інтервал повторюваного тригера має становити не менше 60 секунд.
    func scheduleRepeatingReminder(everyMinutes minutes: Int, title: String, body: String) async throws {
        let clampedMinutes = max(1, minutes)
        let intervalSeconds = TimeInterval(clampedMinutes * 60)

        // Спочатку видаляємо попередній активний таймер, щоб уникнути дублювання
        center.removePendingNotificationRequests(withIdentifiers: [Self.repeatingRequestIdentifier])

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: intervalSeconds,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: Self.repeatingRequestIdentifier,
            content: content,
            trigger: trigger
        )

        try await center.add(request)
    }

    /// Планує одноразове тестове сповіщення через декілька секунд для швидкої демонстрації роботи.
    func scheduleQuickTestNotification(afterSeconds seconds: TimeInterval = 5, title: String, body: String) async throws {
        center.removePendingNotificationRequests(withIdentifiers: [Self.quickTestRequestIdentifier])

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(2, seconds),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: Self.quickTestRequestIdentifier,
            content: content,
            trigger: trigger
        )

        try await center.add(request)
    }

    /// Скасовує запланований повторюваний таймер локальних сповіщень.
    func cancelRepeatingReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.repeatingRequestIdentifier])
    }

    /// Перевіряє в черзі `UNUserNotificationCenter`, чи активний зараз повторюваний запит.
    func hasPendingRepeatingReminder() async -> Bool {
        let requests = await center.pendingNotificationRequests()
        return requests.contains(where: { $0.identifier == Self.repeatingRequestIdentifier })
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
}
