import SwiftUI

enum SkillCategory: String, CaseIterable {
    case backend = "Backend (C# / .NET)"
    case mobile = "Mobile (SwiftUI)"
    case database = "Бази даних (SQL)"
    case tools = "Інструменти (Git / Docker)"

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

enum AvailabilityStatus: String {
    case openToOffers = "Відкритий до пропозицій"
    case studying = "Навчаюсь і практикуюсь"
    case busy = "Працюю над проєктом"
}

struct SkillItem: Identifiable {
    let id = UUID()
    let name: String
    let category: SkillCategory
    let proficiencyPercent: Int
}

struct DeveloperProfile {
    let fullName: String
    let specialization: String
    let university: String
    let groupName: String
    let city: String
    let experienceYears: Double
    let status: AvailabilityStatus
    let bio: String

    let telegramHandle: String?
    let githubUsername: String?
    let websiteURL: String?

    let skills: [SkillItem]

    static let current = DeveloperProfile(
        fullName: "Олексій Мулька",
        specialization: "C# / .NET Developer • Вивчаю Swift та SwiftUI",
        university: "НЛТУ України, кафедра ІПЗ",
        groupName: "Група ІПЗ-31",
        city: "Львів, Україна",
        experienceYears: 0.5,
        status: .openToOffers,
        bio: "Розробляю веб- та десктопні сервіси на C# (.NET, ASP.NET Core, Entity Framework). Зараз активно опановую екосистему Apple, декларативну верстку у SwiftUI та побудову мобільних клієнтів під iOS.",
        telegramHandle: "@A1ex47",
        githubUsername: "github.com/A1exCap",
        websiteURL: nil,
        skills: [
            SkillItem(name: "C# / .NET 8", category: .backend, proficiencyPercent: 90),
            SkillItem(name: "ASP.NET Core API", category: .backend, proficiencyPercent: 85),
            SkillItem(name: "Swift & SwiftUI", category: .mobile, proficiencyPercent: 60),
            SkillItem(name: "PostgreSQL / EF Core", category: .database, proficiencyPercent: 80),
            SkillItem(name: "Git / Docker", category: .tools, proficiencyPercent: 75)
        ]
    )
}
