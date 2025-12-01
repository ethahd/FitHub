//
//  SeedData.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import Foundation
import SwiftData

enum Seeder {
    static func ensureDefaults(in context: ModelContext) {
        let any = try? context.fetch(
            FetchDescriptor<WorkoutClass>(predicate: #Predicate { _ in true })
        )
        if let any, !any.isEmpty { return }

        let runRoad      = WorkoutClass(type: .running, name: "Road Run")
        let runTreadmill = WorkoutClass(type: .running, name: "Treadmill")
        let runTrail     = WorkoutClass(type: .running, name: "Trail")

        let cycStationary = WorkoutClass(type: .cycling, name: "Stationary (Indoor)")
        let cycRoad       = WorkoutClass(type: .cycling, name: "Road")
        let cycTrail      = WorkoutClass(type: .cycling, name: "Trail")

        let wChest = WorkoutClass(type: .weights, name: "Chest")
        let wBack  = WorkoutClass(type: .weights, name: "Back")
        let wLegs  = WorkoutClass(type: .weights, name: "Legs")
        let wArms  = WorkoutClass(type: .weights, name: "Arms")
        let wShoulders = WorkoutClass(type: .weights, name: "Shoulders")

        [runRoad, runTreadmill, runTrail,
         cycStationary, cycRoad, cycTrail,
         wChest, wBack, wLegs, wArms, wShoulders].forEach(context.insert)

        let tplBench = Exercise(name: "Barbell Bench Press", type: .weights, workoutClass: wChest, isTemplate: true)
        let tplRow   = Exercise(name: "Barbell Row",         type: .weights, workoutClass: wBack,  isTemplate: true)
        let tplSquat = Exercise(name: "Back Squat",          type: .weights, workoutClass: wLegs,  isTemplate: true)
        let tplCurl  = Exercise(name: "Hammer Curl",         type: .weights, workoutClass: wArms,    isTemplate: true)
        let tplLatRaise  = Exercise(name: "Lateral Raises",         type: .weights, workoutClass: wShoulders,    isTemplate: true)

        [tplBench, tplRow, tplSquat, tplCurl, tplLatRaise].forEach(context.insert)

        try? context.save()
    }
}
