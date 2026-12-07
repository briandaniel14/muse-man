import SwiftUI

struct PracticeSessionsScreen: View {
    @Environment(PracticeLibrary.self) private var library
    @State private var isLoggingSession = false
    @State private var openedSession: PracticeSession?

    var body: some View {
        PracticeSessionList(sessions: library.practiceSessions(), openedSession: $openedSession)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Log Practice Session", systemImage: "plus") {
                        isLoggingSession = true
                    }
                }
            }
            .sheet(isPresented: $isLoggingSession) {
                LogPracticeSessionSheet()
            }
            .navigationDestination(item: $openedSession) { session in
                PracticeSessionScreen(session: session)
            }
            .timedPracticeSessionToolbar()
            .paperScreen(title: Destination.practiceSessions.title, isFullWidth: true)
    }
}

struct PracticeSessionList: View {
    let sessions: [PracticeSession]
    @Binding var openedSession: PracticeSession?

    var body: some View {
        List(sessions, id: \.id.uri) { session in
            Button {
                openedSession = session
            } label: {
                PracticeSessionRow(session: session)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .paperRow()
        }
        .listStyle(.plain)
        #if os(macOS)
            .safeAreaPadding(.top, Theme.listTopInset)
        #endif
            .overlay {
                if sessions.isEmpty {
                    Text("No Practice Sessions yet")
                        .foregroundStyle(Theme.fadedInk)
                }
            }
    }
}

struct PracticeSessionRow: View {
    @Environment(PracticeLibrary.self) private var library
    let session: PracticeSession

    var body: some View {
        HStack(spacing: Theme.rowSpacing) {
            CoverGrid(songs: library.practisedSongs(in: session.id), size: Theme.rowArtworkSize)
            PracticeSessionSummary(session: session)
        }
        .padding(.vertical, 4)
    }
}

struct PracticeSessionSummary: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline) {
                Text(session.name?.trimmedName ?? "Untitled")
                    .font(Theme.body)
                    .foregroundStyle(session.name?.trimmedName == nil ? Theme.fadedInk : Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(session.startDate.formatted(date: .abbreviated, time: .shortened))
                    .font(Theme.caption)
                    .foregroundStyle(Theme.fadedInk)
                    .lineLimit(1)
                if let duration = session.duration {
                    Text(Duration.seconds(duration).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)))
                        .font(Theme.caption)
                        .foregroundStyle(Theme.fadedInk)
                } else {
                    Text("Running")
                        .font(Theme.caption)
                        .foregroundStyle(Theme.accent)
                }
            }
            if !session.note.isEmpty {
                Text(session.note)
                    .font(Theme.caption)
                    .foregroundStyle(Theme.fadedInk)
            }
        }
    }
}

struct PracticeSessionNameField: View {
    @Environment(PracticeLibrary.self) private var library
    let session: PracticeSession

    var body: some View {
        NameField(label: "Practice Session name", savedName: session.name) { name in
            try? library.renamePracticeSession(id: session.id, to: name)
        }
    }
}
