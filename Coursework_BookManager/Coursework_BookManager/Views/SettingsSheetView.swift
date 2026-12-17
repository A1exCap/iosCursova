import SwiftUI

/// Екран налаштувань Google Books API (опціональний API Key)
struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var apiKey: String = BookAPIConfig.apiKey

    var body: some View {
        NavigationStack {
            Form {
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
                        dismiss()
                    }
                }
            }
        }
    }
}
