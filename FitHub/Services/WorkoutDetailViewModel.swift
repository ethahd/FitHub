//
//  WorkoutDetailViewModel.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import Foundation
import SwiftData
import Observation
import SwiftUI

@Observable
final class WorkoutDetailViewModel {
    var error: String?

    func addExerciseInstance(from template: Exercise, to workout: MainWorkout, context: ModelContext, asWarmup: Bool = false) {
        let nextOrder = (workout.exercises.map { $0.orderIndex }.max() ?? 0) + 1
        let inst = Exercise(
            name: template.name,
            type: template.type,
            workoutClass: template.workoutClass,
            isTemplate: false,
            isWarmup: asWarmup,
            workout: workout,
            templateRefID: template.id,
            orderIndex: nextOrder,
            sets: []
        )
        context.insert(inst)
        workout.exercises.append(inst)
        try? context.save()
    }

    func addCustomExercise(to workout: MainWorkout, name: String, suggestClass: WorkoutClass?, context: ModelContext, asWarmup: Bool = false) {
        let nextOrder = (workout.exercises.map { $0.orderIndex }.max() ?? 0) + 1
        let inst = Exercise(
            name: name,
            type: workout.type,
            workoutClass: suggestClass,
            isTemplate: false,
            isWarmup: asWarmup,
            workout: workout,
            templateRef: nil,
            orderIndex: nextOrder,
            sets: []
        )
        context.insert(inst)
        workout.exercises.append(inst)
        try? context.save()
    }

    func addSet(to exercise: Exercise, reps: Int, weight: Double?, context: ModelContext) {
        let nextIndex = (exercise.sets.map { $0.index }.max() ?? 0) + 1
        let set = ExerciseSet(index: nextIndex, reps: reps, weight: weight, note: nil)
        exercise.sets.append(set)
        try? context.save()
    }

    func moveExercises(in workout: MainWorkout, from src: IndexSet, to dst: Int, context: ModelContext) {
        workout.exercises.sort { $0.orderIndex < $1.orderIndex }
        workout.exercises.move(fromOffsets: src, toOffset: dst)
        for (i, ex) in workout.exercises.enumerated() { ex.orderIndex = i + 1 }
        try? context.save()
    }

    func deleteExercises(in workout: MainWorkout, at offsets: IndexSet, context: ModelContext) {
        for i in offsets { context.delete(workout.exercises[i]) }
        workout.exercises.remove(atOffsets: offsets)
        for (i, ex) in workout.exercises.enumerated() { ex.orderIndex = i + 1 }
        try? context.save()
    }
}
