//
//  TextAnalyzer.swift
//  MoodNotes
//
//  Created by Matthew Hanlon on 12/4/26.
//

import NaturalLanguage

// Our machine-learning logic, all local to the device
struct TextAnalyzer {

    // Sentiment from -1.0 to 1.0 using the system NLTagger.
    // Works for English, Spanish, Portuguese and several other languages.
    static func sentiment(of text: String) -> Double {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }

        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        /// Before we set the string property on the tagger, we can set a breakpoint
        /// and inspect what the trimmed text looks like in the debugger with
        /// `po trimmed`
        tagger.string = trimmed
        if let lang = NLLanguageRecognizer.dominantLanguage(for: trimmed) {
            tagger.setLanguage(lang, range: trimmed.startIndex..<trimmed.endIndex)
        }

        var scores: [Double] = []
        tagger.enumerateTags(in: trimmed.startIndex..<trimmed.endIndex,
                             unit: .paragraph,
                             scheme: .sentimentScore,
                             options: [.omitWhitespace]) { tag, _ in
            /// This is a useful place to set a breakpoint to see which `tag`s are being identified
            /// and what the value of it is... you may see an 'Other' value here, if the language
            /// isn't available on device.
            if let raw = tag?.rawValue, let value = Double(raw) {
                scores.append(value)
            }
            return true
        }

        guard !scores.isEmpty else { return 0 }
        /// This is another good place to set a breakpoint to see if we have more than one score in our `scores` array.
        return scores.reduce(0, +) / Double(scores.count)
    }

    // Dominant language of the text, as a BCP 47 code ("en", "es", "pt").
    static func language(of text: String) -> String {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        return recognizer.dominantLanguage?.rawValue ?? "und"
    }

    // Using the smarts of NLTokenizer to do the word count, which accounts
    // for language quirks rather than a more simplistic splitting on spaces.
    static func wordCount(of text: String) -> Int {
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = text
        return tokenizer.tokens(for: text.startIndex..<text.endIndex).count
    }

    // Ask iOS to fetch sentiment assets for the languages the cohort will
    // type in. Call once at launch; it is a no-op when assets are present.
    // Without this, Spanish and Portuguese entries can come back as
    // `.other` on a device that has never needed those models.
    static func prepareAssets() {
        for lang in [NLLanguage.english, .spanish, .portuguese] {
            NLTagger.requestAssets(for: lang, tagScheme: .sentimentScore) { result, error in
                #if DEBUG
                print("Sentiment assets for \(lang.rawValue): \(result)\(error.map { ", \($0)" } ?? "")")
                #endif
            }
        }
    }

}

