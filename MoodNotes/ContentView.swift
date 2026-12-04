import SwiftUI

struct ContentView: View {
    @Environment(JournalStore.self) private var store
    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            List {
                if let average = store.weeklyAverage {
                    Section("This week") {
                        WeekSummaryView(average: average)
                    }
                }
                Section("Entries") {
                    ForEach(store.entries) { entry in
                        EntryRow(entry: entry)
                    }
                    .onDelete(perform: store.delete)
                }
            }
            .navigationTitle("MoodNotes")
            .toolbar {
                Button("New entry", systemImage: "plus") {
                    showingEditor = true
                }
            }
            .sheet(isPresented: $showingEditor) {
                EntryEditorView()
            }
            .overlay {
                if store.entries.isEmpty {
                    ContentUnavailableView("No entries yet",
                        systemImage: "book.closed",
                        description: Text("Write a few lines about your day."))
                }
            }
        }
    }
}

struct EntryRow: View {
    let entry: JournalEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: entry.mood.symbol)
                .font(.title2)
                .foregroundStyle(color(for: entry.mood))
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.text)
                    .lineLimit(3)
                HStack {
                    Text(entry.date, style: .date)
                    Text("·")
                    Text(entry.language.uppercased())
                    Text("·")
                    Text(entry.sentiment, format: .number.precision(.fractionLength(2)))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func color(for mood: JournalEntry.Mood) -> Color {
        switch mood {
        case .positive: .green
        case .neutral: .gray
        case .negative: .blue
        }
    }
}

struct WeekSummaryView: View {
    let average: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Average mood")
                .font(.caption)
                .foregroundStyle(.secondary)
            // A simple bar from -1 to 1. Learners can replace this with
            // Swift Charts as a stretch goal.
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.quaternary)
                    Capsule()
                        .fill(average >= 0 ? JournalEntry.Mood.positive.tint : JournalEntry.Mood.neutral.tint)
                        .frame(width: geo.size.width * (average + 1) / 2)
                }
            }
            .frame(height: 12)
            Text(average, format: .number.precision(.fractionLength(2)))
                .font(.headline)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .environment(JournalStore())
}

#Preview("Weekly Summary View - Positive") {
    WeekSummaryView(average: 0.8)
}
#Preview("Weekly Summary View - Negative") {
    WeekSummaryView(average: -0.8)
}
