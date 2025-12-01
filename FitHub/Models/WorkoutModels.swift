//
//  MainModels.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import Foundation
import SwiftData


enum MainWorkoutType: String, Codable, CaseIterable, Identifiable {
    case running, cycling, weights, sauna
    var id: String { rawValue }
    var display: String {
        switch self {
        case .running: return "Running"
        case .cycling: return "Cycling"
        case .weights: return "Weights"
        case .sauna:   return "Sauna"
        }
    }
}

@Model
final class WorkoutClass {
    @Attribute(.unique) var id: UUID
    var typeRaw: String         
    var name: String            // e.g., "Treadmill", "Road Run", "Chest"

    init(id: UUID = UUID(), type: MainWorkoutType, name: String) {
        self.id = id
        self.typeRaw = type.rawValue
        self.name = name
    }
    var type: MainWorkoutType { MainWorkoutType(rawValue: typeRaw)! }
}

@Model
final class ExerciseSet {
    @Attribute(.unique) var id: UUID
    var index: Int
    var reps: Int
    var weight: Double?
    var note: String?

    init(id: UUID = UUID(), index: Int, reps: Int, weight: Double? = nil, note: String? = nil) {
        self.id = id
        self.index = index
        self.reps = reps
        self.weight = weight
        self.note = note
    }
}

@Model
final class Exercise {
    // Identity
    @Attribute(.unique) var id: UUID
    var name: String
    var typeRaw: String
    var workoutClass: WorkoutClass?

    // Modes
    var isTemplate: Bool
    var isWarmup: Bool                  

    // Relations
    var workout: MainWorkout?
    var templateRef: Exercise?
    var templateRefID: UUID?

    // Ordering inside a workout
    var orderIndex: Int

    var sets: [ExerciseSet]

    init(
        id: UUID = UUID(),
        name: String,
        type: MainWorkoutType,
        workoutClass: WorkoutClass? = nil,
        isTemplate: Bool,
        isWarmup: Bool = false,
        workout: MainWorkout? = nil,
        templateRef: Exercise? = nil,
        templateRefID: UUID? = nil,
        orderIndex: Int = 0,
        sets: [ExerciseSet] = []
    ) {
        self.id = id
        self.name = name
        self.typeRaw = type.rawValue
        self.workoutClass = workoutClass
        self.isTemplate = isTemplate
        self.isWarmup = isWarmup
        self.workout = workout
        self.templateRef = templateRef
        self.templateRefID = templateRefID
        self.orderIndex = orderIndex
        self.sets = sets
    }

    var type: MainWorkoutType { MainWorkoutType(rawValue: typeRaw)! }
}



@Model
final class MainWorkout {
    @Attribute(.unique) var id: UUID
    var date: Date
    var typeRaw: String
    var workoutClass: WorkoutClass?

    var goal: String?
    var hkWorkoutUUIDString: String?

    var exercises: [Exercise]
    
    var hkActivityTypeRaw: Int?
    var hkStart: Date?
    var hkEnd: Date?
    var hkDuration: Double?
    var hkEnergyKcal: Double?
    var hkDistanceMeters: Double?
    var hkAvgHeartRateBPM: Double?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        type: MainWorkoutType,
        workoutClass: WorkoutClass? = nil,
        goal: String? = nil,
        hkWorkoutUUIDString: String? = nil,
        exercises: [Exercise] = []
    ) {
        self.id = id
        self.date = date
        self.typeRaw = type.rawValue
        self.workoutClass = workoutClass
        self.goal = goal
        self.hkWorkoutUUIDString = hkWorkoutUUIDString
        self.exercises = exercises
    }

    var type: MainWorkoutType { MainWorkoutType(rawValue: typeRaw)! }
}
