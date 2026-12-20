# Звіт до Лабораторної роботи №6
**Тема:** Збереження локальних даних  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Факультет комп'ютерних наук, Кафедра інженерії програмного забезпечення  
**Викладач:** Сало М. Ф.  
**Середовище розробки:** Xcode, Swift, SwiftUI, UserDefaults, FileManager  

---

## 1. Мета роботи
Опанувати способи локального збереження даних в iOS-додатках мовою Swift: використання `UserDefaults` для збереження легких користувацьких налаштувань оформлення інтерфейсу та `FileManager` із `Codable` (JSON) для запису й читання структурованих предметних даних у файловій системі пісочниці додатку.

## 2. Постановка завдання
Взяти за основу проєкт із Лабораторної роботи №5 (музичний каталог Spotify Web API, Варіант №5) та розширити його такими можливостями:
1. Додати **сторінку налаштувань**, яка дозволяє кастомізувати зовнішній вигляд додатку (акцентний колір, тему фону, розмір шрифту — мінімум 2 параметри).
2. Реалізувати збереження обраних налаштувань у **`UserDefaults`** та їх автоматичне завантаження і застосування при старті додатку й побудові UI.
3. Реалізувати збереження та завантаження предметних даних (обраних треків і кешу останнього пошуку зі Spotify API) у локальні JSON-файли в каталозі `Documents` через **`FileManager`**.

## 3. Архітектура розширення (`Lab6_LocalStorage`)
- **`Models/AppearanceModels.swift`** — перерахування `AccentColorOption` (5 кольорів), `BackgroundThemeOption` (Системна, М'ятна, Кремова, Темна) та `FontSizeOption` (4 градації `DynamicTypeSize`).
- **`Models/LocalMusicCacheModels.swift`** — структури `CachedSearchSnapshot` (`Codable`) та `StorageDiagnostics`.
- **`Services/AppearanceSettingsStore.swift`** — `ObservableObject`, що читає ключі `UserDefaults` при ініціалізації (`init`) і миттєво зберігає зміни в `didSet`, забезпечуючи застосування стилю в `Lab6_LocalStorageApp`.
- **`Services/LocalMusicStorageService.swift`** — сервіс роботи з `FileManager.default`, який керує директорією `Documents/Lab6SpotifyStorage` та файлами `favorite_tracks.json` і `search_cache.json` (атомарний запис, JSON-кодування з ISO-8601 датами, очищення та підрахунок розміру).
- **`ViewModels/SavedTracksViewModel.swift`** — керує списком обраних треків, завантажує їх із файлу при старті та підтримує додавання й видалення.
- **`ViewModels/SpotifySearchViewModel.swift`** — після успішного пошуку зберігає знімок у `search_cache.json`, а за відсутності мережі автоматично підвантажує локальний кеш.
- **`Views/MainTabView.swift`, `SpotifyCatalogView.swift`, `SavedTracksView.swift`, `SettingsView.swift`, `TrackDetailView.swift`** — вкладковий інтерфейс із каталогом, офлайн-списком обраних треків та сторінкою налаштувань.

## 4. Ключові фрагменти коду

### 4.1. Завантаження і збереження налаштувань у `UserDefaults` (`AppearanceSettingsStore.swift`)
```swift
init(userDefaults: UserDefaults = .standard) {
    self.userDefaults = userDefaults

    let savedAccentRaw = userDefaults.string(forKey: StorageKeys.accentColor) ?? ""
    self.accentColor = AccentColorOption(rawValue: savedAccentRaw) ?? .spotifyGreen

    let savedThemeRaw = userDefaults.string(forKey: StorageKeys.backgroundTheme) ?? ""
    self.backgroundTheme = BackgroundThemeOption(rawValue: savedThemeRaw) ?? .system

    let savedFontRaw = userDefaults.string(forKey: StorageKeys.fontSize) ?? ""
    self.fontSize = FontSizeOption(rawValue: savedFontRaw) ?? .standard
}
```
У точці входу `Lab6_LocalStorageApp` параметри `appearanceStore` застосовуються до всього дерева `WindowGroup` через модифікатори `.tint(...)`, `.dynamicTypeSize(...)` та `.preferredColorScheme(...)`.

### 4.2. Збереження та читання JSON через `FileManager` (`LocalMusicStorageService.swift`)
```swift
func saveFavoriteTracks(_ tracks: [SpotifyTrack]) throws {
    ensureStorageDirectoryExists()
    let data = try encoder.encode(tracks)
    try data.write(to: favoritesFileURL, options: [.atomic])
}

func loadFavoriteTracks() -> [SpotifyTrack] {
    guard fileManager.fileExists(atPath: favoritesFileURL.path),
          let data = try? Data(contentsOf: favoritesFileURL),
          let tracks = try? decoder.decode([SpotifyTrack].self, from: data) else {
        return []
    }
    return tracks
}
```

## 5. Скріншоти роботи програми
> *[Додайте скріншоти вкладки «Налаштування» зі зміною теми/шрифту, вкладки «Каталог» із новим оформленням та вкладки «Обране (Файли)» зі збереженими треками]*

## 6. Висновки
У ході лабораторної роботи №6 функціонал музичного клієнта Spotify Explorer (ЛР5) доповнено підсистемою локального збереження даних. Реалізовано персоналізацію зовнішнього вигляду через `UserDefaults`, що зберігається між перезапусками, та надійне збереження обраних треків і кешу пошуку у файли JSON у каталозі `Documents` за допомогою `FileManager`.
