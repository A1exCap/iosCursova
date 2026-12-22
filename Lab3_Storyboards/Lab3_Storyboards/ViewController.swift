import UIKit

/// Клас моделі анкети користувача (Лабораторна робота №3).
/// Зберігає всі поля форми та формує текстовий вивід для консолі Xcode.
final class UserQuestionnaire {
    var fullName: String
    var email: String
    var experienceSummary: String
    var specialization: String
    var hasProgrammingExperience: Bool
    var agreesToTerms: Bool
    var submittedAt: Date

    init(
        fullName: String,
        email: String,
        experienceSummary: String,
        specialization: String,
        hasProgrammingExperience: Bool,
        agreesToTerms: Bool,
        submittedAt: Date = Date()
    ) {
        self.fullName = fullName
        self.email = email
        self.experienceSummary = experienceSummary
        self.specialization = specialization
        self.hasProgrammingExperience = hasProgrammingExperience
        self.agreesToTerms = agreesToTerms
        self.submittedAt = submittedAt
    }

    func formattedSummary() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm:ss"
        let formattedDate = formatter.string(from: submittedAt)

        return """
        === АНКЕТА КОРИСТУВАЧА ===
        ПІБ: \(fullName)
        Email: \(email)
        Досвід / коментар: \(experienceSummary)
        Спеціалізація: \(specialization)
        Має досвід у розробці: \(hasProgrammingExperience ? "Так" : "Ні")
        Згода з умовами анкети: \(agreesToTerms ? "Так" : "Ні")
        Час збереження: \(formattedDate)
        ===========================
        """
    }
}

/// Головний контролер анкети користувача, підключений до `Main.storyboard`.
class ViewController: UIViewController {

    // MARK: - IBOutlets (зв'язки з елементами Storyboard)

    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    @IBOutlet weak var fullNameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var experienceTextField: UITextField!

    @IBOutlet weak var specializationPicker: UIPickerView!
    @IBOutlet weak var experienceSwitch: UISwitch!
    @IBOutlet weak var termsSwitch: UISwitch!

    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var resultContainerView: UIView!
    @IBOutlet weak var resultLabel: UILabel!

    // MARK: - Дані контролера

    private let specializationOptions = [
        "iOS / Swift",
        "Backend / Серверна розробка",
        "Full-Stack Web",
        "UI / UX Дизайн",
        "QA / Тестування"
    ]

    private var selectedSpecializationIndex = 0
    private var savedQuestionnaire: UserQuestionnaire?

    // MARK: - Життєвий цикл

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        configureDelegates()
        registerKeyboardNotifications()
        configureDismissKeyboardGesture()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Початкове налаштування інтерфейсу

    private func configureAppearance() {
        if avatarImageView.image == nil {
            avatarImageView.image = UIImage(systemName: "person.crop.circle.fill")
        }
        avatarImageView.layer.cornerRadius = 46
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.borderWidth = 2
        avatarImageView.layer.borderColor = UIColor.systemBlue.withAlphaComponent(0.35).cgColor

        submitButton.layer.cornerRadius = 12
        submitButton.clipsToBounds = true

        resultContainerView.layer.cornerRadius = 12
        resultContainerView.layer.borderWidth = 1
        resultContainerView.layer.borderColor = UIColor.separator.withAlphaComponent(0.35).cgColor
    }

    private func configureDelegates() {
        specializationPicker.dataSource = self
        specializationPicker.delegate = self
        specializationPicker.selectRow(selectedSpecializationIndex, inComponent: 0, animated: false)

        fullNameTextField.delegate = self
        emailTextField.delegate = self
        experienceTextField.delegate = self
    }

    private func configureDismissKeyboardGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleKeyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleKeyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // MARK: - Дія кнопки (IBAction)

    @IBAction func submitButtonTapped(_ sender: UIButton) {
        view.endEditing(true)

        let fullName = sanitizedInput(fullNameTextField.text, fallback: "Мулька Олексій Андрійович")
        let email = sanitizedInput(emailTextField.text, fallback: "@A1ex47")
        let experienceText = sanitizedInput(experienceTextField.text, fallback: "Без коментаря")
        let specialization = specializationOptions[selectedSpecializationIndex]

        let questionnaire = UserQuestionnaire(
            fullName: fullName,
            email: email,
            experienceSummary: experienceText,
            specialization: specialization,
            hasProgrammingExperience: experienceSwitch.isOn,
            agreesToTerms: termsSwitch.isOn
        )
        savedQuestionnaire = questionnaire

        let summary = questionnaire.formattedSummary()
        print(summary)

        resultLabel.textColor = .label
        resultLabel.text = summary
    }

    // MARK: - Допоміжні методи

    private func sanitizedInput(_ rawText: String?, fallback: String) -> String {
        let trimmed = rawText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? fallback : trimmed
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func handleKeyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        let keyboardHeight = view.convert(keyboardFrame, from: nil).intersection(scrollView.frame).height
        scrollView.contentInset.bottom = keyboardHeight + 16
        scrollView.verticalScrollIndicatorInsets.bottom = keyboardHeight + 16
    }

    @objc private func handleKeyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
}

// MARK: - UIPickerViewDataSource & UIPickerViewDelegate

extension ViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return specializationOptions.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return specializationOptions[row]
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedSpecializationIndex = row
    }
}

// MARK: - UITextFieldDelegate

extension ViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === fullNameTextField {
            emailTextField.becomeFirstResponder()
        } else if textField === emailTextField {
            experienceTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}
