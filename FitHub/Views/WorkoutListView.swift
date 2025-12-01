//
//  WorkoutListView.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import SwiftData

struct WorkoutListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \MainWorkout.date, order: .reverse) private var entries: [MainWorkout]

    @State private var vm = WorkoutListViewModel()
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    VStack(spacing: 8) {
                        Text("No workouts yet").font(.headline)
                        Text("Tap + to create your first workout.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } else {
                    List {
                        ForEach(entries) { e in
                            NavigationLink(value: e.id) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(e.type.display).font(.headline)
                                        Text(e.workoutClass?.name ?? "No class")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(e.date, style: .date).font(.caption)
                                }
                            }
                        }
                        .onDelete { vm.delete(context, entries: entries, at: $0) }
                    }
                }
            }
            .navigationTitle("Workouts")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingNew = true } label: { Image(systemName: "plus.circle.fill") }
                }
            }
            .sheet(isPresented: $showingNew) { NewWorkoutSheet() }
            .navigationDestination(for: UUID.self) { id in
                if let w = entries.first(where: { $0.id == id }) {
                    WorkoutDetailView(entry: w)
                }
            }
        }
        .task { vm.seedIfNeeded(context) }
    }
}

#Preview {
    WorkoutListView()
}
