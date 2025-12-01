//
//  AddExerciseSheet.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import SwiftData

struct AddExerciseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let entry: MainWorkout
    let asWarmup: Bool

    @State private var vm = WorkoutDetailViewModel()
    @State private var search = ""
    @State private var selectedClass: WorkoutClass?

    @Query(filter: #Predicate<Exercise> { $0.isTemplate == true }) private var allTemplates: [Exercise]
    @Query private var allClasses: [WorkoutClass]

    private var classesForType: [WorkoutClass] {
        allClasses.filter { $0.type == entry.type }.sorted { $0.name < $1.name }
    }
    private var templatesForType: [Exercise] {
        allTemplates.filter { $0.type == entry.type }
    }
    private var filteredTemplates: [Exercise] {
        let base = templatesForType.filter {
            selectedClass == nil || $0.workoutClass?.id == selectedClass?.id
        }
        let s = search.trimmingCharacters(in: .whitespaces)
        guard !s.isEmpty else { return base.sorted { $0.name < $1.name } }
        return base.filter { $0.name.localizedCaseInsensitiveContains(s) }.sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Filter") {
                    if entry.type == .weights {
                        Picker("Class", selection: $selectedClass) {
                            Text("All classes").tag(Optional<WorkoutClass>.none)
                            ForEach(classesForType) { c in
                                Text(c.name).tag(Optional(c))
                            }
                        }
                    } else {
                        Text("Exercises are only for Weights workouts.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    TextField("Search", text: $search)
                }

                if entry.type == .weights {
                    Section("Templates") {
                        if filteredTemplates.isEmpty {
                            Text("No matching templates").foregroundStyle(.secondary)
                        } else {
                            ForEach(filteredTemplates) { tpl in
                                HStack {
                                    Button {
                                        vm.addExerciseInstance(from: tpl, to: entry, context: context, asWarmup: asWarmup)
                                        dismiss()
                                    } label: {
                                        HStack {
                                            Text(tpl.name)
                                            if let c = tpl.workoutClass {
                                                Text("• \(c.name)")
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                    .buttonStyle(.plain)
                                    Spacer()
                                    Button {
                                        vm.addExerciseInstance(from: tpl, to: entry, context: context, asWarmup: asWarmup)
                                        dismiss()
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                    }
                                }
                                .contentShape(Rectangle()) // allow row tap to trigger
                                .onTapGesture {
                                    vm.addExerciseInstance(from: tpl, to: entry, context: context, asWarmup: asWarmup)
                                    dismiss()
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(asWarmup ? "Add Warm-up" : "Add Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}
