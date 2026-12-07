import SwiftUI

extension View {
    func returnInsertsNewline() -> some View {
        #if os(macOS)
            onKeyPress(.return) {
                NSApp.sendAction(#selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)), to: nil, from: nil)
                return .handled
            }
        #else
            self
        #endif
    }
}
