import SwiftUI

struct AddSongsPicker: View {
    @Environment(PracticeLibrary.self) private var library
    let collectionID: Collection.ID
    @State private var search = ""
    @State private var appleMusicSongs: [CatalogSong] = []
    @State private var isSearching = false

    var body: some View {
        let results = AddSongsResults(
            matching: library.songs(matching: search),
            inCollection: library.songs(in: collectionID),
            appleMusic: search.isEmpty ? [] : appleMusicSongs,
        )
        VStack(spacing: 0) {
            SearchField(prompt: "Title or artist", text: $search)
                .padding(12)
            Hairline()
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    PickerSectionTitle(title: "Library")
                    ForEach(results.librarySongs) { song in
                        PickerRow {
                            try? library.addSong(song.id, to: collectionID)
                        } label: {
                            SongRow(song: song)
                        }
                    }
                    if results.librarySongs.isEmpty {
                        PickerEmptyText(text: search.isEmpty ? "Every Song is in this Collection" : "No matches")
                    }
                    if !search.isEmpty {
                        PickerSectionTitle(title: "Apple Music")
                        ForEach(results.appleMusicSongs) { song in
                            PickerRow {
                                add(song)
                            } label: {
                                CatalogSongLabel(song: song)
                            }
                        }
                        if results.appleMusicSongs.isEmpty {
                            PickerEmptyText(text: isSearching ? "Searching…" : "No matches")
                        }
                    }
                }
            }
        }
        .pickerPopover()
        .task {
            await SongCatalog.warmUp()
        }
        .task(id: search) {
            await find(search)
        }
    }

    private func find(_ term: String) async {
        let term = term.trimmingCharacters(in: .whitespaces)
        guard !term.isEmpty else {
            appleMusicSongs = []
            return
        }
        isSearching = true
        guard await (try? Task.sleep(for: .milliseconds(150))) != nil else {
            return
        }
        let found = await SongCatalog.search(term)
        guard !Task.isCancelled else {
            return
        }
        appleMusicSongs = found
        isSearching = false
    }

    private func add(_ catalogSong: CatalogSong) {
        if let existing = library.songs().first(where: { $0.appleMusicSong?.id == catalogSong.id }) {
            try? library.addSong(existing.id, to: collectionID)
            return
        }
        guard let song = try? library.addSong(
            title: catalogSong.title,
            artist: catalogSong.artist,
            artworkURL: catalogSong.artworkURL,
            appleMusicSong: catalogSong.appleMusicSong,
        ) else {
            return
        }
        try? library.addSong(song.id, to: collectionID)
        let isrcs = catalogSong.versionISRCs(in: appleMusicSongs)
        Task {
            await fillDetails(of: song.id, from: isrcs)
        }
    }

    private func fillDetails(of id: Song.ID, from isrcs: [String]) async {
        guard !isrcs.isEmpty, let details = await SongCatalog.details(isrcs: isrcs),
              var song = library.songs().first(where: { $0.id == id })
        else {
            return
        }
        song.key = details.key
        song.tempo = details.tempo
        try? library.updateSong(song)
    }
}
