import SwiftUI

/// Екран налаштувань Google Books API (опціональний API Key та перемикач Demo-режиму)
struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var apiKey: String = BookAPIConfig.apiKey
    @State private var useDemoMode: Bool = BookAPIConfig.isDemoModeEnabled

    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Джерело даних") {
                    Toggle("Використовувати Demo-каталог", isOn: $useDemoMode)
                    Text("У звичайному режимі додаток звертається до Google Books API (/volumes). Якщо API тимчасово обмежує запити (HTTP 429) або немає інтернету, увімкніть Demo-каталог.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("Google Books API Key (опційно)") {
                    SecureField("Вставте API Key, якщо є", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Text("Публічний пошук працює без ключа, але власний ключ із Google Cloud Console збільшує добовий ліміт запитів.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Налаштування")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        BookAPIConfig.apiKey = apiKey
                        BookAPIConfig.isDemoModeEnabled = useDemoMode
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }
}
