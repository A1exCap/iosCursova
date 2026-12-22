# Звіт до Лабораторної роботи №7 (Локальні нотифікації)
**Тема:** Робота із локальними нотифікаціями (Варіант 5 — Spotify Web API)  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Кафедра інженерії програмного забезпечення  
**Викладач:** Сало М. Ф.  
**Середовище розробки:** Xcode, Swift, SwiftUI, UserNotifications (`UNUserNotificationCenter`)  

---

## 1. Мета роботи
Оволодіння принципами планування та відображення системних локальних сповіщень в iOS за допомогою фреймворку `UserNotifications`, обробки станів дозволу користувача та проєктування коректної поведінки додатку у випадку відмови в дозволі на сповіщення.

## 2. Постановка завдання
Взяти за основу додаток із Лабораторної роботи №5 (музичний клієнт Spotify Explorer, Варіант №5) та розширити його такими можливостями:
1. Реалізувати налаштування в додатку таймера, який планує відсилання локального сповіщення кожні `N` хвилин (`UNTimeIntervalNotificationTrigger` з `repeats: true`).
2. Передбачити функціонал запиту дозволу користувача на надсилання сповіщень (`requestAuthorization(options: [.alert, .sound, .badge])`).
3. Спроєктувати поведінку додатку у випадку заборони використання локальних сповіщень (`.denied`).

## 3. Архітектура проєкту (`Lab7_Notifications`)
- **`Models/NotificationModels.swift`** — перелік `NotificationPermissionState` (`.notDetermined`, `.authorized`, `.denied`) і структура `ReminderTimerConfiguration` з безпечною обробкою опціональних полів (`customNote: String?`, `recommendedTrackTitle: String?`).
- **`Services/LocalNotificationService.swift`** — обгортка над `UNUserNotificationCenter` та реалізація `UNUserNotificationCenterDelegate`, що забезпечує показ банерів `[.banner, .list, .sound]` навіть коли додаток відкритий на передньому плані.
- **`ViewModels/NotificationTimerViewModel.swift`** — управління запитом дозволу, запуском і скасуванням повторюваного таймера кожні `N` хвилин, збереженням конфігурації у `UserDefaults` та переходом до системних налаштувань iOS (`UIApplication.openSettingsURLString`).
- **`Views/NotificationsTimerView.swift`, `MainTabView.swift`, `TrackDetailView.swift`** — інтерфейс керування таймером, пресети інтервалів, прикріплення треку зі Spotify до тексту нагадування та екран обмеженого режиму при забороні сповіщень.

## 4. Ключові фрагменти коду

### 4.1. Планування повторюваного сповіщення кожні `N` хвилин (`LocalNotificationService.swift`)
```swift
func scheduleRepeatingReminder(everyMinutes minutes: Int, title: String, body: String) async throws {
    let clampedMinutes = max(1, minutes)
    let intervalSeconds = TimeInterval(clampedMinutes * 60)

    center.removePendingNotificationRequests(withIdentifiers: [Self.repeatingRequestIdentifier])

    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    content.sound = .default

    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: intervalSeconds, repeats: true)
    let request = UNNotificationRequest(
        identifier: Self.repeatingRequestIdentifier,
        content: content,
        trigger: trigger
    )
    try await center.add(request)
}
```

### 4.2. Поведінка при забороні сповіщень (`NotificationTimerViewModel.swift`)
Якщо статус дозволу дорівнює `.denied`, додаток автоматично вимикає фоновий таймер, показує попереджувальну секцію в UI, пропонує перейти прямо до системних налаштувань iOS через `UIApplication.openSettingsURLString` або відображає резервне внутрішнє сповіщення (`.alert`) всередині додатку. При поверненні користувача з налаштувань iOS (`scenePhase == .active`) статус дозволу оновлюється автоматично.

## 5. Скріншоти роботи програми
> *[Додайте скріншоти системного запиту дозволу на сповіщення, активного таймера кожні N хвилин, банера локального сповіщення та екрана при заборонених сповіщеннях]*

## 6. Висновки
Під час виконання лабораторної роботи додаток Spotify Explorer інтегровано з системним центром нотифікацій `UNUserNotificationCenter`. Реалізовано запит дозволу, планування періодичних локальних сповіщень кожні `N` хвилин, відображення банерів поверх активного додатку та захищений резервний режим роботи у випадку заборони сповіщень користувачем.
