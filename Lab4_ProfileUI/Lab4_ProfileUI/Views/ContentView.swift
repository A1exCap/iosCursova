import SwiftUI

/// Головний екран профілю розробника (Лабораторна робота №4).
/// Використовує декларативний підхід SwiftUI, стеки (`ZStack`, `VStack`, `HStack`),
/// `Spacer`, а також обов'язкові компоненти (`Image`, `Text`, `TextField`) з багатим набором модифікаторів.
struct ContentView: View {
    // Дані профілю та допоміжний форматувальник
    private let profile = DeveloperProfile.current
    private var formatter: ProfileFormatter { ProfileFormatter(profile: profile) }

    // Мінімальний стан (@State) потрібен виключно для прив'язки полів введення TextField
    @State private var visitorName: String = ""
    @State private var visitorContact: String = ""
    @State private var messageText: String = ""
    @State private var isSentBannerVisible: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 1. Верхній блок-шапка з ZStack, фоновими ефектами, аватаром та бейджем
                headerSection

                // 2. Блок із персональною інформацією (VStack, HStack, Spacer, alignmentGuide)
                personalInfoSection

                // 3. Блок "Про мене" та контакти (демонстрація опціональних значень)
                aboutAndContactsSection

                // 4. Секція технічних навичок (HStack, прогрес-бари, модифікатори стилю)
                skillsSection

                // 5. Інтерактивна форма зворотного зв'язку з обов'язковими TextField
                contactFormSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - 1. Шапка профілю (ZStack + Visual Effects + Transform)

    private var headerSection: some View {
        ZStack(alignment: .bottom) {
            // Фонова декоративна картка з градієнтом, розмиттям (blur) та поверненою іконкою (rotationEffect)
            ZStack {
                LinearGradient(
                    colors: [Color.indigo, Color.blue, Color.cyan.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Декоративний символ на задньому плані (демонстрація rotationEffect, opacity, blur, offset)
                Image(systemName: "swift")
                    .font(.system(size: 110))
                    .foregroundColor(.white)
                    .opacity(0.18)
                    .rotationEffect(.degrees(-18))
                    .blur(radius: 1.5)
                    .offset(x: 95, y: -15)

                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 64, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(0.14)
                    .rotationEffect(.degrees(12))
                    .offset(x: -105, y: 18)
            }
            .frame(height: 165)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: Color.blue.opacity(0.28), radius: 12, x: 0, y: 6)
            .padding(.bottom, 48) // Резервуємо місце під виступ аватара знизу

            // Центральний аватар з накладеним індикатором статусу (вкладений ZStack)
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 108, height: 108)
                    .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)

                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 98, height: 98)
                    .foregroundStyle(.indigo, Color(.systemGray5))
                    .scaleEffect(1.02) // Легке масштабування через scaleEffect

                // Зелений статус-бейдж у правому нижньому куті аватара
                ZStack {
                    Circle()
                        .fill(Color(.systemBackground))
                        .frame(width: 28, height: 28)

                    Circle()
                        .fill(Color.green)
                        .frame(width: 20, height: 20)
                }
                .offset(x: -2, y: -2)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - 2. Персональна інформація (VStack + HStack + Spacer + alignmentGuide)

    private var personalInfoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Заголовок з ім'ям та бейджем досвіду через HStack і Spacer
            HStack(alignment: .center) {
                Text(profile.fullName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                Spacer()

                Text(formatter.formattedExperience())
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.indigo)
                    .clipShape(Capsule())
            }

            // Спеціалізація з точним зміщенням alignmentGuide (демонстрація з методички)
            Text(profile.specialization)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.blue)
                .alignmentGuide(.leading) { _ in -2 }

            // Рядок із локацією та групою в HStack
            HStack(spacing: 14) {
                Label(profile.city, systemImage: "mappin.and.ellipse")
                    .font(.footnote)
                    .foregroundColor(.secondary)

                Spacer()

                Label(profile.groupName, systemImage: "graduationcap.fill")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 2)

            // Статус у вигляді плашки
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundColor(.green)
                    .font(.caption)

                Text(profile.status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.green)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.green.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    // MARK: - 3. Секція "Про мене" та Контакти

    private var aboutAndContactsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.text.rectangle")
                    .foregroundColor(.indigo)
                    .font(.headline)
                Text("Про мене")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }

            Text(profile.bio)
                .font(.body)
                .foregroundColor(.secondary)
                .lineSpacing(4)

            Divider()

            // Контактні дані (обробка опціональних String? значень)
            VStack(spacing: 8) {
                contactRow(
                    icon: "building.columns",
                    title: "Навчання",
                    value: profile.university
                )
                contactRow(
                    icon: "paperplane.fill",
                    title: "Telegram",
                    value: formatter.formattedContact(handle: profile.telegramHandle)
                )
                contactRow(
                    icon: "chevron.left.slash.chevron.right",
                    title: "GitHub",
                    value: formatter.formattedContact(handle: profile.githubUsername)
                )
                contactRow(
                    icon: "globe",
                    title: "Вебсайт",
                    value: formatter.formattedContact(handle: profile.websiteURL, fallback: "У розробці")
                )
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    /// Допоміжний компонент рядка контакту (HStack + Spacer + модифікатори тексту)
    private func contactRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 22)

            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .multilineTextAlignment(.trailing)
        }
    }

    // MARK: - 4. Технічні навички (VStack + HStack + ZStack прогрес-бар)

    private var skillsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "cpu")
                    .foregroundColor(.purple)
                    .font(.headline)
                Text("Ключові навички")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Text("\(profile.skills.count) технологій")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            ForEach(profile.skills) { skill in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: skill.category.iconName)
                            .foregroundColor(skill.category.badgeColor)
                            .font(.caption)
                            .frame(width: 18)

                        Text(skill.name)
                            .font(.subheadline)
                            .fontWeight(.medium)

                        Spacer()

                        Text("\(skill.proficiencyPercent)%")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(skill.category.badgeColor)
                    }

                    // Декларативна шкала прогресу за допомогою ZStack та фігур Capsule
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(.systemGray5))
                            .frame(height: 8)

                        Capsule()
                            .fill(skill.category.badgeColor)
                            .frame(width: CGFloat(skill.proficiencyPercent) * 2.5, height: 8)
                            .opacity(0.85)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    // MARK: - 5. Форма зворотного зв'язку (TextField + Button + Модифікатори)

    private var contactFormSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "envelope.badge.fill")
                    .foregroundColor(.blue)
                    .font(.headline)
                Text("Зв'язатися зі мною")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }

            // Поле 1: Ім'я відвідувача
            VStack(alignment: .leading, spacing: 4) {
                Text("Ваше ім'я")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                TextField("Наприклад, Марія", text: $visitorName)
                    .padding(12)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            }

            // Поле 2: Контакт для відповіді
            VStack(alignment: .leading, spacing: 4) {
                Text("Email або Telegram")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                TextField("name@example.com", text: $visitorContact)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .padding(12)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            }

            // Поле 3: Повідомлення
            VStack(alignment: .leading, spacing: 4) {
                Text("Повідомлення")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                TextField("Напишіть запитання або пропозицію...", text: $messageText)
                    .padding(12)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            }

            // Прев'ю введеного тексту
            Text(formatter.buildGreetingPreview(visitorName: visitorName, message: messageText))
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // Кнопки дій в HStack
            HStack(spacing: 12) {
                Button {
                    isSentBannerVisible = !visitorName.trimmingCharacters(in: .whitespaces).isEmpty
                } label: {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("Надіслати")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundColor(.white)
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: Color.blue.opacity(0.3), radius: 5, x: 0, y: 3)
                }

                Button {
                    visitorName = ""
                    visitorContact = ""
                    messageText = ""
                    isSentBannerVisible = false
                } label: {
                    Text("Очистити")
                        .fontWeight(.medium)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .foregroundColor(.red)
                        .background(Color.red.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            // Приклад використання .opacity(...) / .hidden() для візуального статусу відправки
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("Дякую! Ваше повідомлення сформовано.")
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundColor(.green)
            }
            .opacity(isSentBannerVisible ? 1.0 : 0.0)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

#Preview {
    ContentView()
}
