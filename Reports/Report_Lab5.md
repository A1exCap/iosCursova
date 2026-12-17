# Звіт до Лабораторної роботи №5
**Тема:** Робота з REST-API (Варіант 5 — Spotify Web API)  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Факультет комп'ютерних наук, Кафедра інженерії програмного забезпечення  
**Викладач:** Сало М. Ф.  
**Середовище розробки:** Xcode, Swift, SwiftUI, URLSession  

---

## 1. Мета роботи
Оволодіння принципами взаємодії з REST API у мові Swift (`URLSession`, `URLRequest`, `URLComponents`, `JSONDecoder`), структурування проєкту за архітектурним патерном MVVM та виділення окремого прошарку даних (Data Layer).

## 2. Варіант №5 — Постановка завдання
Розробити iOS-додаток для отримання та відображення даних про музику, альбоми, виконавців та плейлисти з **Spotify Web API** (`https://developer.spotify.com/documentation/web-api/`).  
Обов'язкові архітектурні складові:
- **Data Layer** — прошарок даних для виконання HTTP-запитів, OAuth 2.0 авторизації та декодування JSON;
- **MVVM** — моделі даних (`Codable`), `ViewModel` (`ObservableObject`), декларативні `View` у SwiftUI відповідно до рекомендацій Apple HIG.

## 3. Тестування запитів (Postman / cURL)
Spotify Web API використовує протокол **OAuth 2.0 (Client Credentials Flow)**:
1. **Отримання Access Token:**
   - Метод і URL: `POST https://accounts.spotify.com/api/token`
   - Заголовки:
     - `Authorization: Basic <Base64(client_id:client_secret)>`
     - `Content-Type: application/x-www-form-urlencoded`
   - Body (`x-www-form-urlencoded`): `grant_type=client_credentials`
   - Очікувана відповідь (`200 OK`): JSON із полями `access_token`, `token_type` (`"Bearer"`), `expires_in` (`3600`).
2. **Пошук музичного контенту:**
   - Метод і URL: `GET https://api.spotify.com/v1/search?q=Daft+Punk&type=track,album,artist,playlist&limit=10`
   - Заголовок: `Authorization: Bearer <access_token>`
3. **Отримання треків альбому та релізів артиста:**
   - `GET https://api.spotify.com/v1/albums/{id}/tracks`
   - `GET https://api.spotify.com/v1/artists/{id}/albums`

## 4. Архітектура проєкту (`Lab5_SpotifyExplorer`)
Проєкт поділено на чіткі шари:
- **Models (`Models/SpotifyModels.swift`):** структури `SpotifyTokenResponse`, `SpotifySearchResponse`, `SpotifyPagingObject<T>`, `SpotifyTrack`, `SpotifyAlbum`, `SpotifyArtist`, `SpotifyPlaylist`, що реалізують протокол `Codable` та `CodingKeys` для перетворення `snake_case` у `camelCase`.
- **Data Layer (`Services/`):**
  - `SpotifyConfig.swift` — конфігурація ендпоінтів і облікових даних для авторизації в Spotify Web API.
  - `SpotifyError.swift` — перерахування типізованих помилок (`LocalizedError`).
  - `SpotifyAuthService.swift` — реалізація `SpotifyAuthServiceProtocol` для отримання й кешування OAuth2 Bearer-токена.
  - `SpotifyAPIService.swift` — реалізація `SpotifyAPIServiceProtocol` на базі `URLSession.shared` (`async/await`) з автоматичним оновленням токена при коді `401 Unauthorized`.
  - `MockSpotifyData.swift` — резервний Demo-провайдер JSON у форматі Spotify Web API на випадок роботи без мережі або без заданих ключів.
- **ViewModel (`ViewModels/SpotifySearchViewModel.swift`):** клас `SpotifySearchViewModel` (`@MainActor`, `ObservableObject`) керує пошуковим запитом, фільтром категорій (`SpotifySearchFilter`), станом завантаження та помилками.
- **View (`Views/`):** `ContentView`, `TrackDetailView`, `AlbumDetailView`, `ArtistDetailView`, `SettingsView`, `SpotifyArtworkView`.

## 5. Ключові фрагменти коду

### 5.1. Модель даних (`SpotifyModels.swift`)
```swift
struct SpotifyPagingObject<T: Codable>: Codable {
    let href: String?
    let items: [T?] // Безпечно обробляє можливі null-значення у відповідях Spotify
    let limit: Int?
    let offset: Int?
    let total: Int?
    let next: String?

    var validItems: [T] { items.compactMap { $0 } }
}
```

### 5.2. Мережевий запит у Data Layer (`SpotifyAPIService.swift`)
```swift
private func performAuthorizedGET<T: Decodable>(
    url: URL,
    responseType: T.Type,
    retryOnUnauthorized: Bool = true
) async throws -> T {
    let token = try await authService.getValidAccessToken()
    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

    let (data, response) = try await session.data(for: request)
    guard let httpResponse = response as? HTTPURLResponse else {
        throw SpotifyError.networkError(URLError(.badServerResponse))
    }
    if httpResponse.statusCode == 401, retryOnUnauthorized {
        authService.invalidateToken()
        return try await performAuthorizedGET(url: url, responseType: responseType, retryOnUnauthorized: false)
    }
    guard (200...299).contains(httpResponse.statusCode) else {
        let message = String(data: data, encoding: .utf8) ?? "HTTP Error"
        throw SpotifyError.httpError(statusCode: httpResponse.statusCode, message: message)
    }
    return try JSONDecoder().decode(T.self, from: data)
}
```

## 6. Скріншоти роботи програми та перевірки API
> *[Додайте скріншоти запиту в Postman / cURL та скріншоти головного екрану, деталей треку, альбому й виконавця з Xcode Simulator]*

Під час перевірки запитів до реального Spotify Web API успішно підтверджено:
- отримання OAuth 2.0 Bearer-токена через `POST https://accounts.spotify.com/api/token` (`expires_in: 3600`);
- пошук треків, альбомів і виконавців через `GET /v1/search` (`HTTP 200 OK`);
- завантаження списку треків альбому (`/v1/albums/{id}/tracks`) та дискографії виконавця (`/v1/artists/{id}/albums`).

## 7. Висновки
У ході лабораторної роботи №5 створено багатошаровий SwiftUI-додаток із використанням REST API Spotify. Реалізовано окремий прошарок даних (`SpotifyAuthService`, `SpotifyAPIService`), типізоване декодування JSON (`Codable`), реактивний шар MVVM (`SpotifySearchViewModel`) та навігаційний інтерфейс із підтримкою пошуку й фільтрації.
