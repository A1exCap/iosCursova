import SwiftUI

// MARK: - Перерахування (Enums)

/// Категорія технічних навичок розробника.
/// У Swift enum може мати сире значення (`String`) та обчислювані властивості (як методи чи switch-мапінг).
enum SkillCategory: String, CaseIterable {
    case backend = "Backend (C# / .NET)"
    case mobile = "Mobile (SwiftUI)"
    case database = "Бази даних (SQL)"
    case tools = "Інструменти (Git / Docker)"

    /// Колір бейджа для кожної категорії навичок
    var badgeColor: Color {
        switch self {
        case .backend:
            return .purple
        case .mobile:
            return .blue
        case .database:
            return .teal
        case .tools:
            return .orange
        }
    }

    /// Системна іконка SF Symbols для кожної категорії
    var iconName: String {
        switch self {
        case .backend:
            return "server.rack"
        case .mobile:
            return "iphone"
        case .database:
            return "cylinder.split.1x2"
        case .tools:
            return "wrench.and.screwdriver"
        }
    }
}

/// Статус зайнятості або готовності до проєктів
enum AvailabilityStatus: String {
    case openToOffers = "Відкритий до пропозицій"
    case studying = "Навчаюсь і практикуюсь"
    case busy = "Працюю над проєктом"
}

// MARK: - Структури (Structs — типи-значення / Value Types)

/// Окрема навичка розробника.
/// Протокол `Identifiable` (аналог наявності унікального ключа ID) дозволяє SwiftUI-циклу `ForEach` розрізняти елементи.
struct SkillItem: Identifiable {
    let id = UUID()
    let name: String
    let category: SkillCategory
    let proficiencyPercent: Int
}

/// Головна структура з інформацією про студента/розробника.
/// TODO: Перед захистом замініть значення в `DeveloperProfile.current` на свої реальні дані!
struct DeveloperProfile {
    let fullName: String
    let specialization: String
    let university: String
    let groupName: String
    let city: String
    let experienceYears: Double
    let status: AvailabilityStatus
    let bio: String

    // Опціональні значення (`String?` — аналог `string?` у C# nullable reference types)
    let telegramHandle: String?
    let githubUsername: String?
    let websiteURL: String?

    let skills: [SkillItem]

    /// Готовий профіль для відображення на екрані
    static let current = DeveloperProfile(
        fullName: "Олександр Коваленко", // TODO: Вкажіть своє ім'я та прізвище
        specialization: "C# / .NET Developer • Вивчаю Swift та SwiftUI",
        university: "Факультет інформаційних технологій", // TODO: Вкажіть свій ВНЗ / факультет
        groupName: "Група ІПЗ-31", // TODO: Вкажіть свою групу
        city: "Київ, Україна",
        experienceYears: 1.5,
        status: .openToOffers,
        bio: "Розробляю веб- та десктопні сервіси на C# (.NET, ASP.NET Core, Entity Framework). Зараз активно опановую екосистему Apple, декларативну верстку у SwiftUI та побудову мобільних клієнтів під iOS.",
        telegramHandle: "@dev_csharp_swift",
        githubUsername: "github.com/csharp-to-swift",
        websiteURL: nil, // Навмисно nil для демонстрації безпечної роботи з опціоналами (Optional)
        skills: [
            SkillItem(name: "C# / .NET 8", category: .backend, proficiencyPercent: 90),
            SkillItem(name: "ASP.NET Core API", category: .backend, proficiencyPercent: 85),
            SkillItem(name: "Swift & SwiftUI", category: .mobile, proficiencyPercent: 60),
            SkillItem(name: "PostgreSQL / EF Core", category: .database, proficiencyPercent: 80),
            SkillItem(name: "Git / Docker", category: .tools, proficiencyPercent: 75)
        ]
    )
}
