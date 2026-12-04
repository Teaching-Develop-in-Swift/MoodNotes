import SwiftUI

@main struct MoodNotesApp: App {
    @State private var store = JournalStore()

    init() {
        TextAnalyzer.prepareAssets()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
