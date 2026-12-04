//
//  JournalEntry.swift
//  MoodNotes
//
//  Created by Matthew Hanlon on 12/4/26.
//

import Foundation

// One journal entry. Everything the app saves lives here.
// Teaching point: the model stores only what the user typed, plus the
// results of the analysis, so persistence is a single Codable array.
struct JournalEntry: Identifiable, Codable {
    var id = UUID()
    var date = Date()
    var text: String
    var sentiment: Double     // -1.0 (negative) to 1.0 (positive)
    var language: String      // BCP 47 code such as "en", "es", "pt"

    enum Mood {
        case positive, neutral, negative

        var label: String {
            switch self {
            case .positive:
                return "Positive"
            case .neutral:
                return "Neutral"
            case .negative:
                return "Negative"
            }
        }

        var symbol: String {
            switch self {
            case .positive:
                return "sun.max.fill"
            case .neutral:
                return "cloud.fill"
            case .negative:
                return "cloud.rain.fill"
            }
        }
    }

    // The threshold of 0.2 is a value we set for our app after playing around with test results
    // Ask learners: what happens to the "Neutral" band if you change it?
    var mood: Mood {
        if sentiment > 0.2 { .positive }
        else if sentiment < -0.2 { .negative }
        else { .neutral }
    }
}
