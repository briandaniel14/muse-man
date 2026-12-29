import Foundation

public struct AddSongsResults {
    public let librarySongs: [Song]
    public let appleMusicSongs: [CatalogSong]

    public init(matching: [Song], inCollection: [Song], appleMusic: [CatalogSong]) {
        let collectionIDs = Set(inCollection.map(\.id))
        librarySongs = matching.filter { !collectionIDs.contains($0.id) }
        let shownIDs = Set((librarySongs + inCollection).compactMap(\.appleMusicSong?.id))
        appleMusicSongs = appleMusic.filter { !shownIDs.contains($0.id) }
    }
}
