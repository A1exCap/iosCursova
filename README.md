# Swift / UIKit / SwiftUI Labs (Variant 5)

Репозиторій містить виконані лабораторні роботи з розробки мобільних додатків під iOS (Swift / UIKit / SwiftUI / Xcode):

1. **`Lab3_Storyboards/`** — Лабораторна робота №3: Анкета користувача в UIKit / Storyboards (`Main.storyboard`, Auto Layout, `UIScrollView`, `UIStackView`, `@IBOutlet` / `@IBAction`, клас `UserQuestionnaire`).
2. **`Lab4_ProfileUI/`** — Лабораторна робота №4: Побудова базового UI профілю розробника у SwiftUI (`VStack`, `HStack`, `ZStack`, `Spacer`, `Image`, `Text`, `TextField`, модифікатори, `struct`, `class`, `enum`, `Optional`).
3. **`Lab5_SpotifyExplorer/`** — Лабораторна робота №5 (Варіант 5): Робота з REST API (Spotify Web API), OAuth 2.0 Client Credentials (`POST /api/token`), Data Layer (`URLSession` + `Codable`) та MVVM.
4. **`Lab6_LocalStorage/`** — Лабораторна робота №6 (Варіант 5): Розширення ЛР5 локальним збереженням налаштувань вигляду через `UserDefaults` (тема фону, акцентний колір, розмір шрифту) та збереженням треків і кешу пошуку в JSON-файли через `FileManager`.
5. **`Reports/`** — Звіти до лабораторних робіт (`.md` та `.docx`) і пояснювальна записка до курсової роботи.

## Як відкрити лабораторні на Mac

```bash
git clone https://github.com/A1exCap/iosCursova.git
cd iosCursova
open Lab3_Storyboards/Lab3_Storyboards.xcodeproj
open Lab4_ProfileUI/Lab4_ProfileUI.xcodeproj
open Lab5_SpotifyExplorer/Lab5_SpotifyExplorer.xcodeproj
open Lab6_LocalStorage/Lab6_LocalStorage.xcodeproj
```

У Xcode оберіть iOS Simulator (наприклад, **iPhone 15** або **iPhone 16**) і натисніть **Cmd + R**.
