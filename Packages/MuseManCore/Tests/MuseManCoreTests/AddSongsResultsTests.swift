import Foundation
import MuseManCore
import Testing

struct AddSongsResultsTests {
    private let library = PracticeLibrary.inMemory()

    @Test func `a Song already in the Collection is not offered`() throws {
        let wonderwall = try library.addSong(title: "Wonderwall", artist: "Oasis")
        let creep = try library.addSong(title: "Creep", artist: "Radiohead")

        let results = AddSongsResults(matching: [wonderwall, creep], inCollection: [creep], appleMusic: [])

        #expect(results.librarySongs.map(\.title) == ["Wonderwall"])
    }

    @Test func `an Apple Music song already shown from the Library or in the Collection is not offered again`() throws {
        let wonderwall = try library.addSong(title: "Wonderwall", artist: "Oasis", appleMusicSong: appleMusic("1"))
        let creep = try library.addSong(title: "Creep", artist: "Radiohead", appleMusicSong: appleMusic("2"))

        let results = AddSongsResults(
            matching: [wonderwall],
            inCollection: [creep],
            appleMusic: [catalog("1", "Wonderwall"), catalog("2", "Creep"), catalog("3", "Blackbird")],
        )

        #expect(results.appleMusicSongs.map(\.title) == ["Blackbird"])
    }

    private func appleMusic(_ id: String) -> AppleMusicSong? {
        URL(string: "https://music.apple.com/song/\(id)").map { AppleMusicSong(id: id, url: $0) }
    }

    private func catalog(_ id: String, _ title: String) -> CatalogSong {
        CatalogSong(id: id, title: title, artist: "Artist", album: nil, artwork: nil, isrc: nil)
    }
}
