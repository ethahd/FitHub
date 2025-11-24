//
//  NotesModels.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
class JournalEntry {
    @Attribute(.unique) var id: UUID = UUID()
    var createdAt: Date = Date()

    // Link to a HealthKit workout (if attached)
    var hkLink: HKLink?

    // User content
    var title: String?
    var goal: String?
    var focusNotes: [FocusNote] = []
    var exercises: [Exercise] = []
    var runSegments: [RunSegment] = []

    // User categorization (e.g., "Back Day", "Threshold Run")
    var categoryTags: [UserCategory] = []
    
    init(id: UUID = UUID(), createdAt: Date = Date(),hkLink: HKLink? = nil, title: String? = nil, goal: String? = nil, focusNotes: [FocusNote] = [], exercises: [Exercise] = [], runSegments: [RunSegment] = [], categoryTags: [UserCategory] = [] ) {
    self.id = id
    self.createdAt = createdAt
    self.hkLink = hkLink
    self.title = title
    self.goal = goal
    self.focusNotes = focusNotes
    self.exercises = exercises
    self.runSegments = runSegments
    self.categoryTags = categoryTags
    }
    
}

@Model
class HKLink {
    var workoutUUIDString: String // store as String for portability
    var start: Date
    var end: Date
    var activityIdentifier: Int // HKWorkoutActivityType rawValue

    init(uuidString: String, start: Date, end: Date, activityIdentifier: Int) {
        self.workoutUUIDString = uuidString
        self.start = start
        self.end = end
        self.activityIdentifier = activityIdentifier
    }
}

@Model
class UserCategory { // user‑defined, selectable/editable labels
    @Attribute(.unique) var id: UUID = UUID()
    var name: String // e.g., "Back Day", "Threshold Run"
    var colorHex: String? // UI nicety for later
    init(name: String, colorHex: String? = nil) {
        self.name = name
        self.colorHex = colorHex
    }
}

@Model
class FocusNote {
    var timestamp: Date = Date()
    var category: String = "Focus" // or "Interruption", etc.
    var note: String = ""
    
    init(timestamp: Date = Date(), category: String = "Focus", note: String = "") {
        self.timestamp = timestamp
        self.category = category
        self.note = note
    }
}

@Model
class Exercise {
    var name: String // e.g., "Barbell Back Squat"
    var notes: String?
    var sets: [ExerciseSet] = []
    init(name: String, notes: String? = nil) {
        self.name = name;
        self.notes = notes
    }
}

@Model
class ExerciseSet {
    var index: Int
    var reps: Int
    var weight: Double? // store in user’s preferred unit later
    var rpe: Double?
    var note: String?
    var timestamp: Date?
    init(index: Int, reps: Int, weight: Double? = nil, rpe: Double? = nil, note: String? = nil, timestamp: Date? = nil)
    {
        self.index = index;
        self.reps = reps;
        self.weight = weight;
        self.rpe = rpe;
        self.note = note;
        self.timestamp = timestamp
    }
}

@Model
class RunSegment {
    var index: Int
    var label: String? // "Mile 1" or "Interval 3"
    var note: String?
    var startTime: Date?
    var endTime: Date?
    init(index: Int, label: String? = nil, note: String? = nil, startTime: Date? = nil, endTime: Date? = nil) {
        self.index = index;
        self.label = label;
        self.note = note;
        self.startTime = startTime;
        self.endTime = endTime
    }
}
