import SwiftUI

/// Екран налаштувань Google Books API Key
struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var apiKey: String = BookAPIConfig.apiKey

    var body: some View {
        NavigationStack {
            Form {
                Section("Google Books API Key") {
                    TextField("Вставте ключ (AIza...)", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Text("Ключ із Google Cloud Console (Books API) передається в параметрі key= запиту /books/v1/volumes.")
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
