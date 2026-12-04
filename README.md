# MoodNotes

A small SwiftUI journal that uses Apple's Natural Language framework to score the mood of each entry, detect its language, and count its words.

The `Model` folder contains the bare Swift structures for `JournalEntry` and the `JournalStore`, which manages the persistence of the data on disk, and also the `TextAnalyzer`, which is where all our interfacing with the `NaturalLanguage` framework goes.

`ContentView.swift` is the entry point to the app, from a user interface point of view, along with the entry rows and weekly summary view, and `JournalEntryEditorView.swift` includes all the adding entries views.
