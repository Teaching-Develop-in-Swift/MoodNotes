//
//  JournalEntryEditorView.swift
//  MoodNotes
//
//  Created by Matthew Hanlon on 12/4/26.
//

import SwiftUI

// The editor analyzes as the user types, so they can feel how
// individual words move the score. That live feedback is the teaching
// moment: ask learners to find a word that flips the mood.
struct EntryEditorView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""

    private var sentiment: Double { TextAnalyzer.sentiment(of: text) }
    private var language: String { TextAnalyzer.language(of: text) }
    private var words: Int { TextAnalyzer.wordCount(of: text) }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                TextEditor(text: $text)
                    .frame(minHeight: 160)
                    .padding(8)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

                if !text.isEmpty {
                    LiveAnalysisView(sentiment: sentiment,
                                     language: language,
                                     words: words)
                }
                Spacer()
            }
            .padding()
            .navigationTitle("How was today?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.add(text: text)
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct LiveAnalysisView: View {
    let sentiment: Double
    let language: String
    let words: Int

    private var mood: JournalEntry.Mood {
        JournalEntry(text: "", sentiment: sentiment, language: language).mood
    }

    private var languageFlag: String {
        switch self.language.lowercased() {
        case "es":
            return "🇲🇽"
        case "pt":
            return "🇧🇷"
        case "en":
            return "🇮🇪"
        default:
            return "🌐"
        }
    }
    
    var body: some View {
        HStack(spacing: 20) {
            Label(mood.label, systemImage: mood.symbol)
                .foregroundStyle(mood.tint)
            Text("\(languageFlag) \(language.uppercased())")
            Label("\(words) words", systemImage: "textformat")
            Spacer()
            Text(sentiment, format: .number.precision(.fractionLength(2)))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .font(.subheadline)
        .padding(12)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    EntryEditorView()
        .environment(JournalStore())
}

#Preview("Live Analysis View - Neutral Portuguese") {
    LiveAnalysisView(sentiment: 0.2, language: "pt", words: 28)
}

#Preview("Live Analysis View - Positive Spanish") {
    LiveAnalysisView(sentiment: 0.9, language: "es", words: 28)
}

#Preview("Live Analysis View - Negative English") {
    LiveAnalysisView(sentiment: -0.9, language: "en", words: 28)
}

// TODO: What other scenarios might we want to test in the #Preview?


// MARK: -

// This extension is kept here because I really want to
// avoid importing SwiftUI in my model files, so I tend
// to add extensions either in their own dedicated file
// or, in this case, in the view file that uses it.
extension JournalEntry.Mood {
    var tint: Color {
        switch self {
        case .positive:
            return .green
        case .neutral:
            return .primary
        case .negative:
            return .red
        }
    }
}
