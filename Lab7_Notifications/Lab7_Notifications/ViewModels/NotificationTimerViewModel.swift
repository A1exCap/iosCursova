import Foundation
import UIKit

/// ViewModel для управління дозволами на локальні нотифікації, таймером кожні N хвилин
/// та резервною поведінкою додатку у випадку заборони сповіщень користувачем.
final class NotificationTimerViewModel: ObservableObject {
    private static let configStorageKey = "lab7_reminder_timer_configuration"

    @Published private(set) var permissionState: NotificationPermissionState = .notDetermined
    @Published var intervalMinutes: Int {
        didSet { persistConfiguration() }
    }
    @Published var customNoteText: String {
        didSet { persistConfiguration() }
    }
    @Published var selectedTrackTitle: String? {
        didSet { persistConfiguration() }
    }

    @Published private(set) var isTimerActive: Bool = false
    @Published private(set) var statusBannerMessage: String?
    @Published var isInAppFallbackAlertPresented: Bool = false

    private let notificationService: LocalNotificationServiceProtocol
    private let userDefaults: UserDefaults

    init(
        notificationService: LocalNotificationServiceProtocol = LocalNotificationService.shared,
        userDefaults: UserDefaults = .standard
    ) {
        self.notificationService = notificationService
        self.userDefaults = userDefaults

        // Відновлюємо збережені налаштування інтервалу та опціональних полів
        if let data = userDefaults.data(forKey: Self.configStorageKey),
           let saved = try? JSONDecoder().decode(ReminderTimerConfiguration.self, from: data) {
            self.intervalMinutes = max(1, min(saved.intervalMinutes, 180))
            self.customNoteText = saved.customNote ?? ""
            self.selectedTrackTitle = saved.recommendedTrackTitle
            self.isTimerActive = saved.isTimerActive
        } else {
            self.intervalMinutes = 5
            self.customNoteText = ""
            self.selectedTrackTitle = nil
            self.isTimerActive = false
        }

        notificationService.configureForegroundPresentation()
    }

    /// Оновлює статус дозволу (наприклад, під час запуску або після повернення з Налаштувань iOS).
    @MainActor
    func refreshNotificationState() async {
        let currentPermission = await notificationService.fetchPermissionState()
        permissionState = currentPermission

        // Якщо користувач вимкнув сповіщення в системі — автоматично зупиняємо активний таймер
        if currentPermission == .denied {
            if isTimerActive {
                notificationService.cancelRepeatingReminder()
                isTimerActive = false
                persistConfiguration()
            }
        } else if currentPermission == .authorized {
            isTimerActive = await notificationService.hasPendingRepeatingReminder()
            persistConfiguration()
        }
    }

    /// Ініціює запит дозволу на сповіщення у користувача.
    @MainActor
    func requestUserPermission() async {
        do {
            let granted = try await notificationService.requestAuthorization()
            await refreshNotificationState()
            if granted {
                statusBannerMessage = "Дозвіл успішно надано. Тепер можна увімкнути таймер."
            } else {
                statusBannerMessage = "Доступ до сповіщень відхилено користувачем."
            }
        } catch {
            statusBannerMessage = "Помилка запиту дозволу: \(error.localizedDescription)"
        }
    }

    /// Запускає періодичний таймер локальних сповіщень кожні N хвилин.
    /// У випадку заборони дозволу реалізує безпечний резервний сценарій поведінки.
    @MainActor
    func startRepeatingTimer() async {
        let clampedMinutes = max(1, min(intervalMinutes, 180))
        if intervalMinutes != clampedMinutes {
            intervalMinutes = clampedMinutes
        }

        await refreshNotificationState()

        // Якщо дозвіл ще не запитувався — спочатку запитуємо його у користувача
        if permissionState == .notDetermined {
            await requestUserPermission()
        }

        // Поведінка у випадку заборони використання локальних сповіщень
        guard permissionState == .authorized else {
            isTimerActive = false
            persistConfiguration()
            statusBannerMessage = "Неможливо запланувати системний таймер: сповіщення заборонені в iOS."
            isInAppFallbackAlertPresented = true
            return
        }

        let config = currentConfiguration(active: true)
        do {
            try await notificationService.scheduleRepeatingReminder(
                everyMinutes: clampedMinutes,
                title: "Spotify Explorer • Нагадування",
                body: config.resolvedNotificationBody()
            )
            isTimerActive = true
            persistConfiguration()
            statusBannerMessage = "Таймер активний: сповіщення надходитиме кожні \(clampedMinutes) хв."
        } catch {
            statusBannerMessage = "Не вдалося запланувати таймер: \(error.localizedDescription)"
        }
    }

    /// Зупиняє активний таймер сповіщень.
    func stopRepeatingTimer() {
        notificationService.cancelRepeatingReminder()
        isTimerActive = false
        persistConfiguration()
        statusBannerMessage = "Періодичні сповіщення зупинено."
    }

    /// Надсилає швидке тестове сповіщення через 5 секунд для перевірки під час захисту.
    @MainActor
    func triggerQuickTestNotification() async {
        await refreshNotificationState()

        if permissionState == .notDetermined {
            await requestUserPermission()
        }

        guard permissionState == .authorized else {
            isInAppFallbackAlertPresented = true
            statusBannerMessage = "Системні сповіщення вимкнені — показано внутрішнє сповіщення додатку."
            return
        }

        let config = currentConfiguration(active: isTimerActive)
        do {
            try await notificationService.scheduleQuickTestNotification(
                afterSeconds: 5,
                title: "Spotify Explorer (Тест)",
                body: config.resolvedNotificationBody()
            )
            statusBannerMessage = "Тестове сповіщення заплановано — воно з'явиться через 5 секунд."
        } catch {
            statusBannerMessage = "Помилка тестового сповіщення: \(error.localizedDescription)"
        }
    }

    /// Прикріплює назву треку зі Spotify до тексту майбутнього сповіщення.
    func attachRecommendedTrack(_ track: SpotifyTrack?) {
        if let track {
            selectedTrackTitle = "\(track.name) — \(track.artistsDisplay)"
            statusBannerMessage = "Трек «\(track.name)» додано до тексту нагадування."
        } else {
            selectedTrackTitle = nil
        }
    }

    /// Відкриває системні налаштування iOS для цього додатку, щоб користувач міг увімкнути дозвіл.
    func openSystemNotificationSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else {
            return
        }
        UIApplication.shared.open(url)
    }

    private func currentConfiguration(active: Bool) -> ReminderTimerConfiguration {
        let trimmedNote = customNoteText.trimmingCharacters(in: .whitespacesAndNewlines)
        return ReminderTimerConfiguration(
            intervalMinutes: intervalMinutes,
            isTimerActive: active,
            customNote: trimmedNote.isEmpty ? nil : trimmedNote,
            recommendedTrackTitle: selectedTrackTitle
        )
    }

    private func persistConfiguration() {
        let config = currentConfiguration(active: isTimerActive)
        if let encoded = try? JSONEncoder().encode(config) {
            userDefaults.set(encoded, forKey: Self.configStorageKey)
        }
    }
}
