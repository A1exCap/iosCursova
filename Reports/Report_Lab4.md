# Звіт до Лабораторної роботи №4
**Тема:** Побудова базового UI за допомогою SwiftUI  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Факультет комп'ютерних наук, Кафедра інженерії програмного забезпечення  
**Викладач:** Сало М. Ф.  
**Середовище розробки:** Xcode, мова Swift (фреймворк SwiftUI)  

---

## 1. Мета роботи
Оволодіння основними принципами декларативної верстки користувацького інтерфейсу за допомогою фреймворку SwiftUI, вивчення контейнерів (`VStack`, `HStack`, `ZStack`), `Spacer` та основних модифікаторів елементів (`Text`, `Image`, `TextField`, `Shape`).

## 2. Постановка завдання
Створити iOS-додаток мовою Swift у середовищі Xcode, який відображає персональну інформацію про студента/розробника, зверстану за допомогою SwiftUI.  
**Обов'язкові елементи:**
- `Image`
- `Text`
- `TextField`
- Контейнери верстки: `ZStack`, `VStack`, `HStack`, `Spacer`
- Різноманітні модифікатори (кольори, позиціонування, розміри, шрифти, тіні, розмиття, трансформації)
- Використання базових конструкцій Swift: `struct`, `class`, `enum`, `Optional` (`?`), функції.

## 3. Структура проєкту (`Lab4_ProfileUI`)
- `Lab4_ProfileUIApp.swift` — точка входу в додаток (`@main`).
- `Models/ProfileModels.swift` — перерахування `SkillCategory`, `AvailabilityStatus` та структури `SkillItem`, `DeveloperProfile` (включно з опціональними полями `String?`).
- `Helpers/ProfileFormatter.swift` — клас `ProfileFormatter` із методами форматування досвіду та безпечного розпакування опціональних значень (`if let`, `guard`).
- `Views/ContentView.swift` — декларативний інтерфейс профілю.

## 4. Опис реалізації та ключові фрагменти коду

### 4.1. Моделі та перерахування (`ProfileModels.swift`)
Використано `enum` для категорій навичок і статусів, а також `struct` (тип-значення) для зберігання даних профілю та навичок:
```swift
enum SkillCategory: String, CaseIterable {
    case backend = "Backend (C# / .NET)"
    case mobile = "Mobile (SwiftUI)"
    case database = "Бази даних (SQL)"
    case tools = "Інструменти (Git / Docker)"
}

struct DeveloperProfile {
    let fullName: String
    let specialization: String
    let telegramHandle: String?
    let websiteURL: String?
    let skills: [SkillItem]
}
```

### 4.2. Шапка профілю через `ZStack` та візуальні модифікатори (`ContentView.swift`)
Для накладання шарів використано `ZStack`: градієнтний фон, фонові декоративні іконки з модифікаторами `.opacity()`, `.rotationEffect()`, `.blur()`, `.offset()` та круглий аватар зі статус-індикатором із `.shadow()` та `.scaleEffect()`:
```swift
ZStack(alignment: .bottom) {
    ZStack {
        LinearGradient(
            colors: [Color.indigo, Color.blue, Color.cyan.opacity(0.85)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        Image(systemName: "swift")
            .font(.system(size: 110))
            .foregroundColor(.white)
            .opacity(0.18)
            .rotationEffect(.degrees(-18))
            .blur(radius: 1.5)
            .offset(x: 95, y: -15)
    }
    .frame(height: 165)
    .clipShape(RoundedRectangle(cornerRadius: 24))
    .shadow(color: Color.blue.opacity(0.28), radius: 12, x: 0, y: 6)
    .padding(.bottom, 48)
    ...
}
```

### 4.3. Секції інформації (`VStack`, `HStack`, `Spacer`, `alignmentGuide`) та форма (`TextField`)
- У картці профілю використано `VStack(alignment: .leading)`, `HStack`, `Spacer()` та `.alignmentGuide(.leading)`.
- Шкала навичок побудована декларативно через `ZStack(alignment: .leading)` і дві фігури `Capsule()`.
- Секція зворотного зв'язку містить три поля `TextField` (`@State` для двосторонньої прив'язки тексту), попередній перегляд сформованого повідомлення та кнопки `Button` з індикатором стану через `.opacity(...)`.

## 5. Скріншоти роботи програми
> *[Вставте сюди 2–3 скріншоти екрана додатку з Xcode Preview або iOS Simulator]*

## 6. Висновки
Під час виконання лабораторної роботи №4 було опановано декларативний підхід побудови інтерфейсів у SwiftUI, роботу зі стеками (`VStack`, `HStack`, `ZStack`), модифікаторами стилю, позиціонування, візуальних ефектів та трансформацій, а також закріплено базові конструкції мови Swift (`struct`, `class`, `enum`, опціонали).
