import Foundation

/// Локальний провайдер демонстраційних даних у точному форматі Google Books API `/volumes`.
/// Дозволяє продемонструвати роботу додатку, пагінацію та збереження книг навіть без інтернету
/// або при перевищенні квоти Google Books API (HTTP 429).
enum MockBooksData {
    static func search(query: String, startIndex: Int, maxResults: Int) throws -> GoogleBooksResponse {
        let data = Data(sampleGoogleBooksJSON.utf8)
        let fullResponse = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        let allItems = fullResponse.items ?? []

        // Підтримуємо пошук за префіксами intitle: / inauthor:
        let lowercased = query.lowercased()
        let filtered: [BookVolume]
        if lowercased.hasPrefix("intitle:") {
            let term = String(lowercased.dropFirst("intitle:".count)).trimmingCharacters(in: .whitespaces)
            let matches = allItems.filter { $0.title.lowercased().contains(term) }
            filtered = matches.isEmpty ? allItems : matches
        } else if lowercased.hasPrefix("inauthor:") {
            let term = String(lowercased.dropFirst("inauthor:".count)).trimmingCharacters(in: .whitespaces)
            let matches = allItems.filter { $0.authorsFormatted.lowercased().contains(term) }
            filtered = matches.isEmpty ? allItems : matches
        } else {
            let matches = allItems.filter {
                $0.title.lowercased().contains(lowercased) ||
                $0.authorsFormatted.lowercased().contains(lowercased) ||
                $0.descriptionText.lowercased().contains(lowercased)
            }
            filtered = matches.isEmpty ? allItems : matches
        }

        // Імітуємо справжню пагінацію за startIndex та maxResults
        let safeStart = min(max(0, startIndex), filtered.count)
        let safeEnd = min(safeStart + maxResults, filtered.count)
        let pageItems = Array(filtered[safeStart..<safeEnd])

        return GoogleBooksResponse(
            kind: "books#volumes",
            totalItems: filtered.count,
            items: pageItems
        )
    }

    private static let sampleGoogleBooksJSON = """
    {
      "kind": "books#volumes",
      "totalItems": 6,
      "items": [
        {
          "id": "mock_clean_code",
          "volumeInfo": {
            "title": "Clean Code: A Handbook of Agile Software Craftsmanship",
            "authors": ["Robert C. Martin"],
            "publisher": "Prentice Hall",
            "publishedDate": "2008-08-01",
            "description": "Even bad code can function. But if code isn't clean, it can bring a development organization to its knees. This book presents practical principles, patterns, and practices for writing clean, maintainable code.",
            "pageCount": 464,
            "categories": ["Computers", "Software Engineering"],
            "averageRating": 4.7,
            "ratingsCount": 142
          }
        },
        {
          "id": "mock_swift_prog",
          "volumeInfo": {
            "title": "Swift Programming: The Big Nerd Ranch Guide",
            "authors": ["Matthew Mathias", "John Gallagher"],
            "publisher": "Big Nerd Ranch Guides",
            "publishedDate": "2020-11-10",
            "description": "A comprehensive guide to the Swift programming language, covering optionals, value types vs reference types, protocol-oriented programming, error handling, and modern concurrency.",
            "pageCount": 440,
            "categories": ["Computers", "iOS Development"],
            "averageRating": 4.6,
            "ratingsCount": 68
          }
        },
        {
          "id": "mock_csharp_depth",
          "volumeInfo": {
            "title": "C# in Depth",
            "authors": ["Jon Skeet"],
            "publisher": "Manning Publications",
            "publishedDate": "2019-03-23",
            "description": "C# in Depth explores the subtleties and evolution of C#, including generics, LINQ, async/await, and pattern matching, helping developers write expressive and reliable .NET code.",
            "pageCount": 528,
            "categories": ["Computers", ".NET"],
            "averageRating": 4.9,
            "ratingsCount": 115
          }
        },
        {
          "id": "mock_pragmatic",
          "volumeInfo": {
            "title": "The Pragmatic Programmer",
            "authors": ["David Thomas", "Andrew Hunt"],
            "publisher": "Addison-Wesley",
            "publishedDate": "2019-09-13",
            "description": "Updated 20th anniversary edition with practical approaches to software architecture, orthogonal design, debugging, and continuous engineering craftsmanship.",
            "pageCount": 352,
            "categories": ["Computers"],
            "averageRating": 4.8,
            "ratingsCount": 210
          }
        },
        {
          "id": "mock_dune",
          "volumeInfo": {
            "title": "Dune",
            "authors": ["Frank Herbert"],
            "publisher": "Ace Books",
            "publishedDate": "1965-08-01",
            "description": "Set on the desert planet Arrakis, Dune tells the story of young Paul Atreides as his noble family accepts stewardship of the most valuable and dangerous substance in the universe.",
            "pageCount": 688,
            "categories": ["Fiction", "Science Fiction"],
            "averageRating": 4.8,
            "ratingsCount": 530
          }
        },
        {
          "id": "mock_kobzar",
          "volumeInfo": {
            "title": "Кобзар",
            "authors": ["Тарас Шевченко"],
            "publisher": "А-БА-БА-ГА-ЛА-МА-ГА",
            "publishedDate": "2014-01-01",
            "description": "Повна збірка поезій Тараса Шевченка, що стала духовною основою української літератури та культури.",
            "pageCount": 704,
            "categories": ["Poetry", "Ukrainian Literature"],
            "averageRating": 5.0,
            "ratingsCount": 340
          }
        }
      ]
    }
    """
}
