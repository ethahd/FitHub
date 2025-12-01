//
//  AddExerciseTemplateSheet.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import SwiftData

struct AddExerciseTemplateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name: String = ""
    @State private var type: MainWorkoutType = .weights
    @State private var selectedClass: WorkoutClass?

    @Query private var allClasses: [WorkoutClass]

    private var classesForType: [WorkoutClass] {
        allClasses.filter { $0.type == type }.sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Exercise") {
                    TextField("Name (e.g., Barbell Row)", text: $name)
                }
                Section("Classification") {
                    Picker("Main Type", selection: $type) {
                        ForEach(MainWorkoutType.allCases) { t in
                            Text(t.display).tag(t)
                        }
                    }
                    Picker("Workout Class", selection: $selectedClass) {
                        Text("None").tag(Optional<WorkoutClass>.none)
                        ForEach(classesForType) { c in
                            Text(c.name).tag(Optional(c))
                        }
                    }
                }
            }
            .navigationTitle("New Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        let tpl = Exercise(
                            name: trimmed,
                            type: type,
                            workoutClass: selectedClass,
                            isTemplate: true
                        )
                        context.insert(tpl)
                        try? context.save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
