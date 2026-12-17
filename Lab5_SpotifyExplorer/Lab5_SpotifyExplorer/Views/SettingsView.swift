import SwiftUI

/// Екран налаштування ключів Spotify API або перемикання у Demo-режим
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var clientID: String = SpotifyConfig.clientID
    @State private var clientSecret: String = SpotifyConfig.clientSecret
    @State private var useDemoMode: Bool = SpotifyConfig.isDemoModeEnabled

    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Режим роботи") {
                    Toggle("Використовувати Demo JSON-дані", isOn: $useDemoMode)
                    Text("Якщо власні ключі Spotify Developer не вказані, додаток автоматично використовує Demo-режим на тестовому JSON.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("Облікові дані Spotify Developer") {
                    TextField("Client ID", text: $clientID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: clientID) { _, _ in
                            autoDisableDemoIfCredentialsPresent()
                        }

                    SecureField("Client Secret", text: $clientSecret)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: clientSecret) { _, _ in
                            autoDisableDemoIfCredentialsPresent()
                        }
                }

                Section("Як отримати ключі") {
                    Text("1. Відкрийте developer.spotify.com/dashboard\n2. Створіть новий додаток (App)\n3. Скопіюйте Client ID та Client Secret і вставте вище\n4. Вимкніть Demo-режим та натисніть Зберегти.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Налаштування API")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        SpotifyConfig.clientID = clientID
                        SpotifyConfig.clientSecret = clientSecret
                        SpotifyConfig.isDemoModeEnabled = useDemoMode
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }

    private func autoDisableDemoIfCredentialsPresent() {
        let hasID = !clientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasSecret = !clientSecret.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if hasID && hasSecret {
            useDemoMode = false
        }
    }
}
