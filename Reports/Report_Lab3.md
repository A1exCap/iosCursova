# Звіт до Лабораторної роботи №3
**Тема:** Побудова базового UI за допомогою Storyboards  
**Студент:** Мулька Олексій Андрійович, група ІПЗ-31  
**Заклад освіти:** Національний лісотехнічний університет України, Факультет комп'ютерних наук, Кафедра інженерії програмного забезпечення  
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
- `AppDelegate.swift` — конфігурація життєвого циклу додатку UIKit.
- `SceneDelegate.swift` — керування вікном сцени та запуском `Main.storyboard`.
- `Models/UserQuestionnaire.swift` — клас `UserQuestionnaire`, що зберігає всі поля анкети (`fullName`, `email`, `experienceSummary`, `specialization`, `hasProgrammingExperience`, `agreesToTerms`, `submittedAt`) та формує звіт методом `formattedSummary()`.
- `ViewController.swift` — контролер анкети з `@IBOutlet`-посиланнями, `@IBAction` обробником кнопки та реалізацією `UIPickerViewDataSource`, `UIPickerViewDelegate`, `UITextFieldDelegate`.
- `Main.storyboard` — сцена анкети на базі `UIScrollView` (`contentLayoutGuide` / `frameLayoutGuide`), вертикальних і горизонтальних `UIStackView` та обмежень Auto Layout відносно `Safe Area`.
- `Assets.xcassets/ProfileAvatar.imageset` — растровий ресурс зображення профілю (`1x`, `2x`, `3x`).

## 4. Реалізація ключових механізмів

### 4.1. Клас моделі анкети (`UserQuestionnaire.swift`)
```swift
final class UserQuestionnaire {
    var fullName: String
    var email: String
    var experienceSummary: String
    var specialization: String
    var hasProgrammingExperience: Bool
    var agreesToTerms: Bool
    var submittedAt: Date
    ...
}
```

### 4.2. Обробка натискання кнопки (`ViewController.swift`)
```swift
@IBAction func submitButtonTapped(_ sender: UIButton) {
    view.endEditing(true)

    let questionnaire = UserQuestionnaire(
        fullName: sanitizedInput(fullNameTextField.text, fallback: "Мулька Олексій Андрійович"),
        email: sanitizedInput(emailTextField.text, fallback: "@A1ex47"),
        experienceSummary: sanitizedInput(experienceTextField.text, fallback: "Без коментаря"),
        specialization: specializationOptions[selectedSpecializationIndex],
        hasProgrammingExperience: experienceSwitch.isOn,
        agreesToTerms: termsSwitch.isOn
    )
    savedQuestionnaire = questionnaire

    let summary = questionnaire.formattedSummary()
    print(summary)
    resultLabel.text = summary
}
```

### 4.3. Адаптивність верстки (Auto Layout)
- Кореневий `UIScrollView` прив'язаний до `Safe Area`, тому поля анкети не перекриваються вирізом екрана (`Dynamic Island` / `Notch`) чи індикатором Home у жодній орієнтації.
- Вміст усередині `UIScrollView` згруповано у вертикальний `UIStackView`, ширина якого дорівнює ширині `frameLayoutGuide`. Це дозволяє формі автоматично підлаштовувати ширину на будь-якому iPhone/iPad та прокручуватись у ландшафтній орієнтації чи при відкритті екранної клавіатури.

## 5. Скріншоти роботи програми
> *[Додайте скріншоти з Xcode Simulator у портретній і ландшафтній орієнтаціях та скріншот виводу анкети у консолі Xcode]*

## 6. Висновки
Під час виконання лабораторної роботи №3 створено UIKit-додаток на основі Storyboards. Реалізовано анкету користувача з усіма обов'язковими компонентами (`UIImageView`, `UITextField`, `UILabel`, `UISwitch`, `UIPickerView`, `UIButton`), зв'язано графічні елементи з контролером через `@IBOutlet` і `@IBAction`, описано модель `UserQuestionnaire` та налаштовано адаптивний інтерфейс за допомогою Auto Layout і `UIScrollView`.
