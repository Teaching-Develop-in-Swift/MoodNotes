//
//  JournalStore.swift
//  MoodNotes
//
//  Created by Matthew Hanlon on 12/4/26.
//

import Foundation
import Observation
import SwiftUI

// Holds the entries and saves them as JSON in the app's Documents folder.
// Teaching point: the store knows nothing about SwiftUI or ML; it just
// loads, saves and sorts.
@Observable
final class JournalStore {
    private(set) var entries: [JournalEntry] = []

    private let fileURL: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory,
                                            in: .userDomainMask)[0]
        return docs.appendingPathComponent("entries.json")
    }()

    init() {
        load()
    }

    func add(text: String) {
        let entry = JournalEntry(text: text, sentiment: TextAnalyzer.sentiment(of: text), language: TextAnalyzer.language(of: text))
        entries.insert(entry, at: 0)
        save()
    }

    func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        save()
    }

    // Average sentiment of the last seven days, or nil if there are none.
    var weeklyAverage: Double? {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: .now)!
        let recent = entries.filter { $0.date >= cutoff }
        guard !recent.isEmpty else { return nil }
        return recent.map(\.sentiment).reduce(0, +) / Double(recent.count)
    }

    private func load() {
        /// This is a useful place to walk through for understanding the sequence that happens
        /// when we load a file.
        guard let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode([JournalEntry].self, from: data)
        else { return }
        entries = saved
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        /// Likewise, when saving our entries this is a useful place to set a breakpoint where we can
        /// inspect what JSON-encoded data looks like. Use `po String(data: data, encoding: .utf8)`
        /// or consider adding a property for your JSONEncoder like this:
        ///  ```
        ///  let encoder = JSONEncoder()
        ///  encoder.outputFormatting = .prettyPrinted
        ///  guard let data = try? encoder.encode(...
        ///  ```
        ///  And print that out, as above.
        try? data.write(to: fileURL, options: .atomic)
    }
}
