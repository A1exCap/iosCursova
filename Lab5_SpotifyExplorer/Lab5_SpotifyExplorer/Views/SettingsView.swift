import SwiftUI

/// Екран налаштування ключів Spotify Developer API (Client ID та Client Secret)
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var clientID: String = SpotifyConfig.clientID
    @State private var clientSecret: String = SpotifyConfig.clientSecret

    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Облікові дані Spotify Developer") {
                    TextField("Client ID", text: $clientID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("Client Secret", text: $clientSecret)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section {
                    Text("Ключі використовуються для отримання OAuth 2.0 Bearer-токена через Client Credentials Flow (accounts.spotify.com/api/token).")
                        .font(.caption)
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
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }
}
