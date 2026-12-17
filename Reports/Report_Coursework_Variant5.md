# Пояснювальна записка до Курсової роботи (Індивідуальне завдання №5)
**Тема:** «Менеджер книг (Літературний)»  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Факультет комп'ютерних наук, Кафедра інженерії програмного забезпечення  
**Викладач:** Сало М. Ф.  
**Джерело даних:** Google Books API (`/volumes`)  
**Технології:** Swift 5, SwiftUI, URLSession, FileManager + Codable, UIKit (`UIImagePickerController`)  

---

## 1. Призначення та мета проєкту
Розробити мобільний iOS-додаток для пошуку книг за назвою або автором через Google Books REST API, перегляду детальної інформації (обкладинка, анотація, рейтинг, видавництво, кількість сторінок), ведення власного локального **«Списку для читання»** з офлайн-доступом до обкладинок, а також створення й прив'язки **фото-нотаток за допомогою камери** пристрою.

## 2. Виконання вимог завдання (Варіант 5)

| Вимога | Реалізоване рішення |
|---|---|
| **1. SwiftUI (View)** | Екран пошуку (`BookSearchView`), екран результатів із пагінацією (`BookResultsView`), детальний екран книги з великою обкладинкою та повним описом (`BookDetailView`), вкладка збережених книг (`ReadingListView`, `SavedBookDetailView`). |
| **2. Swift (Model)** | Структури `GoogleBooksResponse`, `BookVolume`, `VolumeInfo`, `ImageLinks` (`BookModels.swift`), що коректно декодують `items`, вкладені `volumeInfo` та `imageLinks` (з автоматичним оновленням `http://` -> `https://` для Apple App Transport Security). Локальні моделі `SavedBook` і `BookPhotoNote` (`SavedBookModels.swift`). |
| **3. MVVM (ViewModel)** | `BookSearchViewModel` — обробка пошуку (`intitle:`, `inauthor:`, загальний), пагінація результатів через `startIndex` і `maxResults`, дедуплікація результатів та збереження історії запитів. `ReadingListViewModel` — керування локальним списком книг та фото-нотатками. |
| **4. Networking** | `BookAPIService` — формування запитів через `URLComponents` / `URLQueryItem` (`q=`, `startIndex=`, `maxResults=`, опційно `key=`), обробка статус-кодів (включно з `429 Rate Limit`), асинхронне завантаження зображень обкладинок та резервний режим Demo-даних (`MockBooksData`). |
| **5. Локальне Збереження** | `ReadingListStorageService` — збереження масиву `SavedBook` у файл `Documents/reading_list.json` (`JSONEncoder`/`JSONDecoder`), а файлів обкладинок — у `Documents/BookCovers/` для повноцінної роботи без інтернету. |
| **6. Системні Ресурси** | `CameraPickerView` (`UIViewControllerRepresentable` поверх `UIImagePickerController`) — запуск системної камери (або галереї / тестового знімка в iOS Simulator), стискання в JPEG та прикріплення фото-нотатки до конкретної збереженої книги у `Documents/BookNotes/`. Додано дозволи `NSCameraUsageDescription` і `NSPhotoLibraryUsageDescription` в `Info.plist`. |

## 3. Структура проєкту (`Coursework_BookManager`)
Репозиторій проєкту: `https://github.com/A1exCap/curs`
- `Coursework_BookManagerApp.swift` — ініціалізація додатку та спільного `ReadingListViewModel` через `.environmentObject(...)`.
- `Info.plist` — опис дозволів конфіденційності на доступ до камери та фотогалереї.
- `Models/BookModels.swift`, `Models/SavedBookModels.swift` — мережеві та локальні `Codable`-моделі.
- `Services/BookAPIError.swift`, `BookAPIService.swift`, `MockBooksData.swift`, `ReadingListStorageService.swift` — мережевий шар та файлове сховище.
- `ViewModels/BookSearchViewModel.swift`, `ReadingListViewModel.swift` — бізнес-логіка та реактивний стан (MVVM).
- `Views/` — `MainTabView`, `BookSearchView`, `BookResultsView`, `BookRowView`, `BookDetailView`, `ReadingListView`, `SavedBookDetailView`, `CameraPickerView`, `BookCoverView`, `SettingsSheetView`.

## 4. Особливості реалізації
1. **Пагінація Google Books API:** параметр `startIndex` зсувається на кількість отриманих книг (`pageSize = 15`). Перед додаванням у масив `books` виконується дедуплікація за `id`, що захищає SwiftUI-список `ForEach` від дублікатів при динамічному зміщенні видачі на сервері.
2. **Безпечні URL обкладинок (ATS):** Google Books часто повертає посилання на обкладинки з префіксом `http://`. Метод `ImageLinks.bestSecureURL` замінює протокол на `https://`, щоб система безпеки iOS не блокувала завантаження зображень.
3. **Адаптивна робота з камерою:** на фізичному iPhone відкривається системна камера (`UIImagePickerController.SourceType.camera`). На симуляторі Xcode, де апаратна камера відсутня, додаток коректно пропонує вибір із фотогалереї або генерацію тестового знімка сторінки (`SampleBookNoteGenerator`), що гарантує стабільну демонстрацію без збоїв.

## 5. Скріншоти роботи додатку
> *[Додайте скріншоти екранів: 1) Пошук; 2) Список результатів; 3) Детальний екран книги; 4) Список для читання; 5) Фото-нотатка в деталях збереженої книги]*

## 6. Висновки
Розроблено повнофункціональний iOS-додаток «Менеджер книг» за архітектурою MVVM. Додаток успішно інтегрує зовнішній REST API Google Books із пагінацією, реалізує локальне сховище книг та зображень на базі `FileManager`, а також залучає апаратні ресурси пристрою (камеру) через інтеграцію UIKit у SwiftUI.
