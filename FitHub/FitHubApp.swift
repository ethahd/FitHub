//
//  FitHubApp.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import SwiftUI
import SwiftData

@main
struct FitHubApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            MainWorkout.self,
            WorkoutClass.self,
            Exercise.self,
            ExerciseSet.self
        ])
    }
}




