//
//  ProfileView.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//


import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Exercise> { $0.isTemplate == true }) private var allTemplates: [Exercise]

    @State private var vm = ProfileViewModel()
    @State private var selectedType: MainWorkoutType? = .weights
    @State private var showingNewTemplate = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Filter by type", selection: $selectedType) {
                        Text("All Types").tag(Optional<MainWorkoutType>.none)
                        ForEach(MainWorkoutType.allCases) { t in
                            Text(t.display).tag(Optional(t))
                        }
                    }
                    TextField("Search exercises", text: $vm.search)
                }

                Section("Exercises") {
                    let items = vm.filteredTemplates(allTemplates, type: selectedType)
                    if items.isEmpty {
                        Text("No matching exercises").foregroundStyle(.secondary)
                    } else {
                        ForEach(items) { tpl in
                            NavigationLink {
                                ExerciseHistoryView(template: tpl)
                            } label: {
                                HStack {
                                    Text(tpl.name)
                                    Spacer()
                                    if let c = tpl.workoutClass {
                                        Text(c.name).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Exercise Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewTemplate = true
                    } label: {
                        Label("New Exercise", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingNewTemplate) {
                AddExerciseTemplateSheet()
            }
        }
    }
}
