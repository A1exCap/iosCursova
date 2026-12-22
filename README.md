# Swift / UIKit / SwiftUI Labs (Variant 5)

Репозиторій містить виконані лабораторні роботи з розробки мобільних додатків під iOS (Swift / UIKit / SwiftUI / Xcode):

1. **`Lab3_Storyboards/`** — Лабораторна робота №3: Анкета користувача в UIKit / Storyboards (`Main.storyboard`, Auto Layout, `UIScrollView`, `UIStackView`, `@IBOutlet` / `@IBAction`, клас `UserQuestionnaire` у `ViewController.swift`).
2. **`Lab4_ProfileUI/`** — Лабораторна робота №4: Побудова базового UI профілю розробника у SwiftUI (`VStack`, `HStack`, `ZStack`, `Spacer`, `Image`, `Text`, `TextField`, модифікатори, `struct`, `class`, `enum`, `Optional`).
3. **`Lab5_SpotifyExplorer/`** — Лабораторна робота №5 (Варіант 5): Робота з REST API (Spotify Web API), OAuth 2.0 Client Credentials (`POST /api/token`), Data Layer (`URLSession` + `Codable`) та MVVM.
4. **`Lab6_LocalStorage/`** — Лабораторна робота №6 (Варіант 5): Розширення ЛР5 локальним збереженням налаштувань вигляду через `UserDefaults` (тема фону, акцентний колір, розмір шрифту) та збереженням треків і кешу пошуку в JSON-файли через `FileManager`.
5. **`Lab7_Notifications/`** — Лабораторна робота №7 / №8 (Варіант 5): Робота із системними локальними нотифікаціями (`UNUserNotificationCenter`), запит дозволу, повторюваний таймер кожні `N` хвилин та резервна поведінка при забороні сповіщень.
6. **`Reports/`** — Звіти до лабораторних робіт (`.md` та `.docx`) і пояснювальна записка до курсової роботи.

## Як відкрити лабораторні на Mac

```bash
git clone https://github.com/A1exCap/iosCursova.git
cd iosCursova
open Lab3_Storyboards/Lab3_Storyboards.xcodeproj
open Lab4_ProfileUI/Lab4_ProfileUI.xcodeproj
open Lab5_SpotifyExplorer/Lab5_SpotifyExplorer.xcodeproj
open Lab6_LocalStorage/Lab6_LocalStorage.xcodeproj
open Lab7_Notifications/Lab7_Notifications.xcodeproj
```

Якщо репозиторій вже склонований раніше — перед відкриттям підтягніть оновлення:
```bash
cd iosCursova
git pull origin main
```
