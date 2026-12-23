import SwiftUI

/// Екран локально збережених треків, які читаються з файлу `favorite_tracks.json` (FileManager).
struct SavedTracksView: View {
    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore
    @EnvironmentObject private var savedTracksViewModel: SavedTracksViewModel
    @State private var durationSortOrder: TrackDurationSortOrder = .asc

    private var sortedFavorites: [SpotifyTrack] {
        savedTracksViewModel.favoriteTracks.sorted { lhs, rhs in
            let leftDuration = lhs.durationMs ?? 0
            let rightDuration = rhs.durationMs ?? 0
            switch durationSortOrder {
            case .asc:
                return leftDuration < rightDuration
            case .desc:
                return leftDuration > rightDuration
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if savedTracksViewModel.favoriteTracks.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "folder.badge.plus")
                            .font(.system(size: 46))
                            .foregroundColor(appearanceStore.accentColor.color)

                        Text("Збережених треків немає")
                            .font(.headline)

                        Text("Натисніть іконку закладки біля будь-якого треку на вкладці «Каталог», щоб зберегти його у файл Documents/Lab6SpotifyStorage/favorite_tracks.json.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        Section {
                            HStack {
                                Label("Файл сховища", systemImage: "doc.text.fill")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("favorite_tracks.json")
                                    .font(.caption.monospaced())
                            }
                            HStack {
                                Label("Розмір на диску", systemImage: "internaldrive")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(savedTracksViewModel.storageDiagnostics.formattedTotalSize)
                                    .font(.subheadline.weight(.medium))
                            }
                            HStack {
                                Label("Сортування (тривалість)", systemImage: "arrow.up.arrow.down")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Picker("Сортування", selection: $durationSortOrder) {
                                    ForEach(TrackDurationSortOrder.allCases) { order in
                                        Text(order.rawValue).tag(order)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 145)
                            }
                        }
                        .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)

                        Section("Збережені треки (\(sortedFavorites.count))") {
                            ForEach(sortedFavorites) { track in
                                NavigationLink {
                                    TrackDetailView(track: track)
                                } label: {
                                    HStack(spacing: 12) {
                                        SpotifyArtworkView(
                                            url: track.coverURL,
                                            systemPlaceholder: "music.note",
                                            size: 48
                                        )

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(track.name)
                                                .font(.headline)
                                                .lineLimit(1)
                                            Text(track.artistsDisplay)
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                                .lineLimit(1)
                                        }

                                        Spacer()

                                        Text(track.formattedDuration)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                            }
                            .onDelete { offsets in
                                let tracksToDelete = offsets.map { sortedFavorites[$0] }
                                for track in tracksToDelete {
                                    savedTracksViewModel.toggleFavorite(track)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(appearanceStore.backgroundTheme.backgroundColor.ignoresSafeArea())
            .navigationTitle("Обране (Файли)")
            .toolbar {
                if !savedTracksViewModel.favoriteTracks.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Очистити", role: .destructive) {
                            savedTracksViewModel.clearAllFavorites()
                        }
                    }
                }
            }
            .onAppear {
                savedTracksViewModel.refreshDiagnostics()
            }
        }
    }
}
