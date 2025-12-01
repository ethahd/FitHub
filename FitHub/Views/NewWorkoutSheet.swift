//
//  WorkoutSheet.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import SwiftData

struct NewWorkoutSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var type: MainWorkoutType = .running
    @State private var selectedClass: WorkoutClass?
    @State private var goal: String = ""

    @Query private var allClasses: [WorkoutClass]

    var filteredClasses: [WorkoutClass] {
        allClasses.filter { $0.type == type }.sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Main", selection: $type) {
                        ForEach(MainWorkoutType.allCases) { t in
                            Text(t.display).tag(t)
                        }
                    }
                    Picker("Class", selection: $selectedClass) {
                        Text("None").tag(Optional<WorkoutClass>.none)
                        ForEach(filteredClasses) { c in
                            Text(c.name).tag(Optional(c))
                        }
                    }
                }
                Section("Goal") {
                    TextField("What do you want to accomplish?", text: $goal, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
            }
            .navigationTitle("New Workout")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let w = MainWorkout(type: type, workoutClass: selectedClass, goal: goal.isEmpty ? nil : goal)
                        context.insert(w)
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
    }
}


