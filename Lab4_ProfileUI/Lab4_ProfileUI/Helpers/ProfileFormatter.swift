import Foundation

/// Допоміжний клас (Class — посилальний тип / Reference Type) для форматування даних профілю.
/// Продемонстровано використання `class`, функцій та безпечного розпакування опціональних значень (`Optional`).
final class ProfileFormatter {
    private let profile: DeveloperProfile

    init(profile: DeveloperProfile) {
        self.profile = profile
    }

    /// Повертає відформатований досвід роботи (приклад функції з поверненням рядка)
    func formattedExperience() -> String {
        String(format: "%.1f р. досвіду", profile.experienceYears)
    }

    /// Безпечно розпаковує опціональний контакт за допомогою `if let` та `??` (nil-coalescing operator)
    func formattedContact(handle: String?, fallback: String = "Не вказано") -> String {
        if let unwrappedHandle = handle, !unwrappedHandle.isEmpty {
            return unwrappedHandle
        }
        return fallback
    }

    /// Формує вітальний текст для інтерактивної форми зворотного зв'язку за допомогою `guard let`
    func buildGreetingPreview(visitorName: String, message: String) -> String {
        let trimmedName = visitorName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return "Введіть ваше ім'я вище, щоб сформувати персональне звернення."
        }

        let cleanMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanMessage.isEmpty {
            return "Вітаю, \(trimmedName)! Залиште текст повідомлення нижче."
        }
        return "Повідомлення від \(trimmedName): «\(cleanMessage)»"
    }
}
