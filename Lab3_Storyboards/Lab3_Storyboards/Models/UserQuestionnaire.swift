import Foundation

/// Клас моделі анкети користувача (вимога Лабораторної роботи №3).
/// Інкапсулює дані усіх елементів форми та формує вивід для консолі Xcode.
final class UserQuestionnaire {
    var fullName: String
    var email: String
    var experienceSummary: String
    var specialization: String
    var hasProgrammingExperience: Bool
    var agreesToTerms: Bool
    var submittedAt: Date

    init(
        fullName: String,
        email: String,
        experienceSummary: String,
        specialization: String,
        hasProgrammingExperience: Bool,
        agreesToTerms: Bool,
        submittedAt: Date = Date()
    ) {
        self.fullName = fullName
        self.email = email
        self.experienceSummary = experienceSummary
        self.specialization = specialization
        self.hasProgrammingExperience = hasProgrammingExperience
        self.agreesToTerms = agreesToTerms
        self.submittedAt = submittedAt
    }

    /// Повертає форматований текстовий опис анкети для друку в консоль і показу на екрані.
    func formattedSummary() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm:ss"
        let formattedDate = formatter.string(from: submittedAt)

        return """
        === АНКЕТА КОРИСТУВАЧА ===
        ПІБ: \(fullName)
        Email: \(email)
        Досвід / коментар: \(experienceSummary)
        Спеціалізація: \(specialization)
        Має досвід у розробці: \(hasProgrammingExperience ? "Так" : "Ні")
        Згода з умовами анкети: \(agreesToTerms ? "Так" : "Ні")
        Час збереження: \(formattedDate)
        ===========================
        """
    }
}
