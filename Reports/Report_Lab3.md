# Звіт до Лабораторної роботи №3
**Тема:** Побудова базового UI за допомогою Storyboards  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Кафедра інженерії програмного забезпечення  
**Викладач:** Сало М. Ф.  
**Середовище розробки:** Xcode, Swift, UIKit, Interface Builder (Storyboards)  

---

## 1. Мета роботи
Освоїти побудову користувацького інтерфейсу iOS-додатків у фреймворку UIKit за допомогою візуального редактора Storyboards (`Main.storyboard`), налаштування адаптивних обмежень Auto Layout (`Stack View`, `UIScrollView`, `Safe Area`) та зв'язування елементів інтерфейсу з кодом через `@IBOutlet` і `@IBAction`.

## 2. Постановка завдання
Створити одноекранний UIKit-додаток у Xcode на базі Storyboards, що реалізує анкету користувача додатку з обов'язковим використанням елементів:
- `UIImageView` (`UIImage`)
- `UITextField`
- `UILabel`
- `UISwitch`
- `UIPickerView`
- `UIButton`

Також необхідно:
1. Створити окремий клас мовою Swift із полями, що відповідають полям анкети.
2. При натисканні на кнопку передати дані з форми в екземпляр класу та вивести їх у консоль Xcode (`print`).
3. Забезпечити адаптивну верстку для різних розмірів екранів iPhone/iPad у портретній та ландшафтній орієнтаціях.

## 3. Структура проєкту (`Lab3_Storyboards`)
- `AppDelegate.swift` / `SceneDelegate.swift` — стандартний життєвий цикл UIKit-додатку та сцени для запуску `Main.storyboard`.
- `ViewController.swift` — містить клас моделі `UserQuestionnaire` (з усіма полями анкети та методом `formattedSummary()`) і контролер `ViewController` з `@IBOutlet`-посиланнями, `@IBAction` обробником кнопки та реалізацією `UIPickerViewDataSource`, `UIPickerViewDelegate`, `UITextFieldDelegate`.
- `Main.storyboard` — сцена анкети на базі `UIScrollView` (`contentLayoutGuide` / `frameLayoutGuide`), вертикальних і горизонтальних `UIStackView` та обмежень Auto Layout відносно `Safe Area`.
- `Assets.xcassets/ProfileAvatar.imageset` — растровий ресурс зображення профілю (`1x`, `2x`, `3x`).

## 4. Скріншоти роботи програми
> *[Додайте скріншоти з Xcode Simulator у портретній і ландшафтній орієнтаціях та скріншот виводу анкети у консолі Xcode]*

## 5. Висновки
Під час виконання лабораторної роботи №3 створено UIKit-додаток на основі Storyboards. Реалізовано анкету користувача з усіма обов'язковими компонентами (`UIImageView`, `UITextField`, `UILabel`, `UISwitch`, `UIPickerView`, `UIButton`), зв'язано елементи з `ViewController` через `@IBOutlet` і `@IBAction`, описано клас `UserQuestionnaire` та налаштовано адаптивний інтерфейс через Auto Layout і `UIScrollView`.
