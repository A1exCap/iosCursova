import Foundation

final class ProfileFormatter {
    private let profile: DeveloperProfile

    init(profile: DeveloperProfile) {
        self.profile = profile
    }

    func formattedExperience() -> String {
        String(format: "%.1f р. досвіду", profile.experienceYears)
    }

    func formattedContact(handle: String?, fallback: String = "Не вказано") -> String {
        if let unwrappedHandle = handle, !unwrappedHandle.isEmpty {
            return unwrappedHandle
        }
        return fallback
    }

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
