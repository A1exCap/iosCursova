import SwiftUI
import UIKit

/// Екран налаштування таймера локальних сповіщень, запиту дозволу користувача
/// та обробки стану заборони сповіщень в iOS.
struct NotificationsTimerView: View {
    @EnvironmentObject private var viewModel: NotificationTimerViewModel

    private let quickPresets = [1, 5, 15, 30]

    var body: some View {
        NavigationStack {
            Form {
                permissionSection

                if viewModel.permissionState == .denied {
                    deniedBehaviorSection
                }

                timerConfigurationSection
                actionsSection

                if let statusMessage = viewModel.statusBannerMessage {
                    Section("Останній статус") {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Локальні сповіщення")
            .alert(
                "Сповіщення вимкнені в iOS",
                isPresented: $viewModel.isInAppFallbackAlertPresented
            ) {
                Button("Відкрити Налаштування iOS") {
                    viewModel.openSystemNotificationSettings()
                }
                Button("Залишити внутрішній режим", role: .cancel) {}
            } message: {
                Text("Додаток не може надсилати фонові системні нотифікації без дозволу. Увімкніть сповіщення у системних налаштуваннях iOS або використовуйте нагадування всередині додатку.")
            }
        }
    }

    // MARK: - Секція статусу дозволу

    private var permissionSection: some View {
        Section("Дозвіл на сповіщення") {
            HStack(spacing: 12) {
                Image(systemName: viewModel.permissionState.systemIcon)
                    .font(.title3)
                    .foregroundColor(permissionAccentColor)

                VStack(alignment: .leading, spacing: 3) {
                    Text(viewModel.permissionState.title)
                        .font(.headline)
                    Text(permissionSubtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)

            if viewModel.permissionState == .notDetermined {
                Button {
                    Task { await viewModel.requestUserPermission() }
                } label: {
                    Label("Запитати дозвіл на сповіщення", systemImage: "checkmark.shield")
                }
            }
        }
    }

    // MARK: - Поведінка при забороні сповіщень

    private var deniedBehaviorSection: some View {
        Section("Увага • Обмежений режим") {
            VStack(alignment: .leading, spacing: 8) {
                Text("Доступ до локальних сповіщень заборонено.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.red)

                Text("Системний фоновий таймер заблоковано політикою конфіденційності iOS. Щоб отримувати періодичні сповіщення кожні N хвилин, надайте дозвіл у системних налаштуваннях.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 2)

            Button {
                viewModel.openSystemNotificationSettings()
            } label: {
                Label("Відкрити Налаштування iOS", systemImage: "gear")
            }
        }
    }

    // MARK: - Налаштування інтервалу N хвилин та тексту

    private var timerConfigurationSection: some View {
        Section("Параметри таймера (кожні N хвилин)") {
            Stepper(value: $viewModel.intervalMinutes, in: 1...180) {
                HStack {
                    Text("Інтервал")
                    Spacer()
                    Text("кожні \(viewModel.intervalMinutes) хв")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Швидкий вибір інтервалу")
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 8) {
                    ForEach(quickPresets, id: \.self) { preset in
                        Button {
                            viewModel.intervalMinutes = preset
                        } label: {
                            Text("\(preset) хв")
                                .font(.caption.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(
                                    viewModel.intervalMinutes == preset
                                        ? Color.blue
                                        : Color(uiColor: .tertiarySystemFill)
                                )
                                .foregroundColor(viewModel.intervalMinutes == preset ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.vertical, 4)

            TextField("Текст нагадування (опціонально)", text: $viewModel.customNoteText)

            if let trackTitle = viewModel.selectedTrackTitle {
                HStack {
                    Label(trackTitle, systemImage: "music.note")
                        .font(.caption)
                        .lineLimit(1)
                    Spacer()
                    Button("Прибрати") {
                        viewModel.attachRecommendedTrack(nil)
                    }
                    .font(.caption)
                }
            }
        }
    }

    // MARK: - Запуск / зупинка таймера

    private var actionsSection: some View {
        Section("Керування розкладом") {
            HStack {
                Text("Стан таймера")
                Spacer()
                Text(viewModel.isTimerActive ? "Активний (кожні \(viewModel.intervalMinutes) хв)" : "Зупинено")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(viewModel.isTimerActive ? .green : .secondary)
            }

            Button {
                Task { await viewModel.startRepeatingTimer() }
            } label: {
                Label(
                    viewModel.isTimerActive
                        ? "Оновити таймер (\(viewModel.intervalMinutes) хв)"
                        : "Запустити таймер (кожні \(viewModel.intervalMinutes) хв)",
                    systemImage: "timer"
                )
            }

            if viewModel.isTimerActive {
                Button(role: .destructive) {
                    viewModel.stopRepeatingTimer()
                } label: {
                    Label("Зупинити періодичні сповіщення", systemImage: "stop.circle")
                }
            }

            Button {
                Task { await viewModel.triggerQuickTestNotification() }
            } label: {
                Label("Тестове сповіщення (через 5 сек)", systemImage: "paperplane")
            }
        }
    }

    private var permissionAccentColor: Color {
        switch viewModel.permissionState {
        case .authorized:
            return .green
        case .notDetermined:
            return .orange
        case .denied:
            return .red
        }
    }

    private var permissionSubtitle: String {
        switch viewModel.permissionState {
        case .authorized:
            return "Додаток може планувати й показувати локальні банери."
        case .notDetermined:
            return "Натисніть кнопку нижче або запустіть таймер для запиту дозволу."
        case .denied:
            return "Сповіщення вимкнені користувачем — увімкнено резервний сценарій."
        }
    }
}
