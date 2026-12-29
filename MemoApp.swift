import SwiftUI

@main
struct MemoApp: App {
    @StateObject private var game = EmojiMemoGame()

    var body: some Scene {
        WindowGroup {
            EmojiMemoGameView(viewModel: game)
        }
    }
}
