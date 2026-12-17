import SwiftUI
import UIKit

/// Головний екран профілю розробника (Лабораторна робота №4).
/// Використовує декларативний підхід SwiftUI, стеки (`ZStack`, `VStack`, `HStack`),
/// `Spacer`, а також обов'язкові компоненти (`Image`, `Text`, `TextField`) із модифікаторами.
struct ContentView: View {
    private let profile = DeveloperProfile.current
    private var formatter: ProfileFormatter { ProfileFormatter(profile: profile) }

    @State private var visitorName: String = ""
    @State private var visitorContact: String = ""
    @State private var messageText: String = ""
    @State private var isSentBannerVisible: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                headerSection
                personalInfoSection
                aboutAndContactsSection
                skillsSection
                contactFormSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    // MARK: - 1. Шапка профілю (ZStack + Visual Effects + Transform)

    private var headerSection: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.85), Color.indigo.opacity(0.9)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: "swift")
                    .font(.system(size: 100))
                    .foregroundColor(.white)
                    .opacity(0.16)
                    .rotationEffect(.degrees(-15))
                    .blur(radius: 1.2)
                    .offset(x: 95, y: -12)

                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(0.14)
                    .rotationEffect(.degrees(10))
                    .offset(x: -100, y: 16)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
            .padding(.bottom, 46)

            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(uiColor: .systemBackground))
                    .frame(width: 104, height: 104)
                    .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 3)

                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 94, height: 94)
                    .foregroundStyle(.blue, Color(uiColor: .systemGray5))
                    .scaleEffect(1.02)

                ZStack {
                    Circle()
                        .fill(Color(uiColor: .systemBackground))
                        .frame(width: 26, height: 26)

                    Circle()
                        .fill(Color.green)
                        .frame(width: 18, height: 18)
                }
                .offset(x: -2, y: -2)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - 2. Персональна інформація (VStack + HStack + Spacer + alignmentGuide)

    private var personalInfoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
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
                    .background(Color.blue)
                    .clipShape(Capsule())
            }

            Text(profile.specialization)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .alignmentGuide(.leading) { _ in 0 }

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

            HStack(spacing: 8) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 8, height: 8)

                Text(profile.status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.green)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.green.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - 3. Секція "Про мене" та Контакти

    private var aboutAndContactsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Про мене")
                .font(.headline)

            Text(profile.bio)
                .font(.body)
                .foregroundColor(.secondary)
                .lineSpacing(3)

            Divider()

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
                    value: formatter.formattedContact(handle: profile.websiteURL, fallback: "Не вказано")
                )
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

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
                Text("Ключові навички")
                    .font(.headline)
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
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                    }

                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(uiColor: .systemGray5))
                            .frame(height: 8)

                        Capsule()
                            .fill(skill.category.badgeColor)
                            .frame(width: CGFloat(skill.proficiencyPercent) * 2.4, height: 8)
                            .opacity(0.85)
                    }
                }
                .padding(.vertical, 3)
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - 5. Форма зворотного зв'язку (TextField + Button + Модифікатори)

    private var contactFormSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Зв'язатися зі мною")
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                Text("Ваше ім'я")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField("Введіть ім'я", text: $visitorName)
                    .padding(11)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(uiColor: .systemGray4), lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Email або Telegram")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField("name@example.com", text: $visitorContact)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(11)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(uiColor: .systemGray4), lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Повідомлення")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField("Текст повідомлення...", text: $messageText)
                    .padding(11)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(uiColor: .systemGray4), lineWidth: 1)
                    )
            }

            Text(formatter.buildGreetingPreview(visitorName: visitorName, message: messageText))
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 12) {
                Button {
                    isSentBannerVisible = !visitorName.trimmingCharacters(in: .whitespaces).isEmpty
                } label: {
                    Text("Надіслати")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(.white)
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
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
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("Повідомлення сформовано.")
                    .font(.footnote)
                    .foregroundColor(.green)
            }
            .opacity(isSentBannerVisible ? 1.0 : 0.0)
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
