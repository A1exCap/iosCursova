import SwiftUI

/// Сторінка налаштувань (Лабораторна робота №6).
/// Керує темою оформлення, акцентним кольором і розміром шрифту (UserDefaults),
/// локальними файлами (FileManager) та ключами Spotify Web API.
struct SettingsView: View {
    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore
    @EnvironmentObject private var searchViewModel: SpotifySearchViewModel
    @EnvironmentObject private var savedTracksViewModel: SavedTracksViewModel

    @State private var clientID: String = SpotifyConfig.clientID
    @State private var clientSecret: String = SpotifyConfig.clientSecret
    @State private var apiSavedBanner: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Акцентний колір (UserDefaults)") {
                    HStack(spacing: 14) {
                        ForEach(AccentColorOption.allCases) { option in
                            Button {
                                appearanceStore.accentColor = option
                            } label: {
                                VStack(spacing: 6) {
                                    ZStack {
                                        Circle()
                                            .fill(option.color)
                                            .frame(width: 34, height: 34)

                                        if appearanceStore.accentColor == option {
                                            Circle()
                                                .stroke(Color.primary, lineWidth: 2.5)
                                                .frame(width: 42, height: 42)
                                        }
                                    }
                                    Text(option.rawValue)
                                        .font(.caption2)
                                        .foregroundColor(.primary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)

                Section("Тема та шрифт (UserDefaults)") {
                    Picker("Тема фону", selection: $appearanceStore.backgroundTheme) {
                        ForEach(BackgroundThemeOption.allCases) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Розмір тексту: \(appearanceStore.fontSize.rawValue)")
                            .font(.subheadline)
                        Picker("Розмір шрифту", selection: $appearanceStore.fontSize) {
                            ForEach(FontSizeOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.vertical, 4)

                    Button("Скинути налаштування вигляду") {
                        appearanceStore.resetToDefaults()
                    }
                }
                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)

                Section("Локальні файли (FileManager)") {
                    HStack {
                        Text("Збережених треків")
                        Spacer()
                        Text("\(savedTracksViewModel.favoriteTracks.count)")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Зайнятий обсяг")
                        Spacer()
                        Text(savedTracksViewModel.storageDiagnostics.formattedTotalSize)
                            .foregroundColor(.secondary)
                    }

                    Button("Очистити кеш пошуку") {
                        savedTracksViewModel.clearSearchCache()
                    }

                    Button("Видалити всі збережені треки", role: .destructive) {
                        savedTracksViewModel.clearAllFavorites()
                    }

                    if let status = savedTracksViewModel.lastStatusMessage {
                        Text(status)
                            .font(.caption)
                            .foregroundColor(appearanceStore.accentColor.color)
                    }
                }
                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)

                Section("Spotify Developer API") {
                    TextField("Client ID", text: $clientID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("Client Secret", text: $clientSecret)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Button("Застосувати ключі та оновити пошук") {
                        SpotifyConfig.clientID = clientID
                        SpotifyConfig.clientSecret = clientSecret
                        apiSavedBanner = "Ключі збережено в UserDefaults"
                        Task { await searchViewModel.refreshAfterCredentialsChange() }
                    }

                    if let apiSavedBanner {
                        Text(apiSavedBanner)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
            }
            .scrollContentBackground(.hidden)
            .background(appearanceStore.backgroundTheme.backgroundColor.ignoresSafeArea())
            .navigationTitle("Налаштування")
            .onAppear {
                savedTracksViewModel.refreshDiagnostics()
            }
        }
    }
}
