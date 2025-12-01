//
//  ExerciseHistoryView.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import SwiftData

struct ExerciseHistoryView: View {
    let template: Exercise

    @Environment(\.modelContext) private var context
    @State private var vm = ProfileViewModel()
    @State private var occurrences: [Exercise] = []   // fetched & filtered manually

    // Group occurrences by workout (sorted by date desc)
    private var groupedByWorkout: [(workout: MainWorkout, items: [Exercise])] {
        // retain only instances that actually have a workout
        let withWorkout = occurrences.compactMap { $0.workout != nil ? $0 : nil }
        let grouped = Dictionary(grouping: withWorkout) { $0.workout!.id }
        // unique workouts sorted by date desc
        let workouts = grouped
            .compactMap { _, items in items.first?.workout }
            .sorted { $0.date > $1.date }
        return workouts.map { w in (w, grouped[w.id] ?? []) }
    }

    var body: some View {
        List {
            SummaryBar(template: template, occurrences: occurrences, vm: vm)

            if groupedByWorkout.isEmpty {
                Text("No history yet for \(template.name).")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(groupedByWorkout, id: \.workout.id) { pair in
                    Section(header: Text(pair.workout.date, style: .date)) {
                        Text("\(pair.workout.type.display) • \(pair.workout.workoutClass?.name ?? "No class")")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        ForEach(pair.items) { ex in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ex.name).bold()
                                ForEach(ex.sets.sorted { $0.index < $1.index }) { s in
                                    Text("Set \(s.index): \(s.reps) reps\(s.weight != nil ? " @ \(Int(s.weight!))" : "")")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(template.name)
        .onAppear(perform: fetchOccurrences)
    }

    private func fetchOccurrences() {
        // 1) Broad fetch (no predicate) to dodge macro/type headaches
        let all = (try? context.fetch(FetchDescriptor<Exercise>())) ?? []

        // 2) Filter in memory with plain Swift
        //    NOTE: templateRefID is Optional<UUID>; compare to Optional(template.id)
        let key = Optional(template.id)
        occurrences = all
            .filter { !$0.isTemplate && $0.templateRefID == key }
            .sorted { $0.orderIndex < $1.orderIndex }
    }
}

private struct SummaryBar: View {
    let template: Exercise
    let occurrences: [Exercise]
    let vm: ProfileViewModel

    var body: some View {
        let pr = vm.summarizePRs(for: occurrences)
        VStack(alignment: .leading, spacing: 8) {
            Text("Summary").font(.headline)
            HStack {
                VStack(alignment: .leading) {
                    Text("Best Weight").font(.caption).foregroundStyle(.secondary)
                    Text(pr.bestWeight != nil ? "\(Int(pr.bestWeight!))" : "—")
                        .font(.title3).bold()
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Best Est. 1RM").font(.caption).foregroundStyle(.secondary)
                    Text(pr.bestOneRM != nil ? "\(Int(pr.bestOneRM!))" : "—")
                        .font(.title3).bold()
                }
                Spacer()
                VStack(alignment: .leading) {
                    let delta = pr.vol30d - pr.volPrev30d
                    Text("30-Day Volume").font(.caption).foregroundStyle(.secondary)
                    Text("\(Int(pr.vol30d))").font(.title3).bold()
                    Text(delta == 0 ? "vs prev: —"
                           : (delta > 0 ? "▲ \(Int(delta))" : "▼ \(Int(-delta))"))
                    .font(.caption2)
                    .foregroundStyle(delta > 0 ? .green : (delta < 0 ? .red : .secondary))
                }
            }
        }
        .padding(.vertical, 6)
    }
}
