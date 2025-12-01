//
//  WorkoutDetailView.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//


import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    @Environment(\.modelContext) private var context
    @State private var vm = WorkoutDetailViewModel()
    @Bindable var entry: MainWorkout

    @State private var showAddWarmup = false
    @State private var showAddExercise = false

    // NEW: HealthKit link sheet
    @State private var showLinkSheet = false

    private var warmups: [Exercise] {
        entry.exercises.filter { $0.isWarmup }.sorted { $0.orderIndex < $1.orderIndex }
    }
    private var mains: [Exercise] {
        entry.exercises.filter { !$0.isWarmup }.sorted { $0.orderIndex < $1.orderIndex }
    }

    var body: some View {
        Form {
           
            Section("Overview") {
                HStack { Text("Type"); Spacer(); Text(entry.type.display).foregroundStyle(.secondary) }
                HStack { Text("Class"); Spacer(); Text(entry.workoutClass?.name ?? "—").foregroundStyle(.secondary) }
                DatePicker("Date", selection: $entry.date, displayedComponents: [.date, .hourAndMinute])
                TextField(
                    "Goal",
                    text: Binding(get: { entry.goal ?? "" }, set: { entry.goal = $0 }),
                    axis: .vertical
                )
                .lineLimit(3, reservesSpace: true)
            }

            Section {
                if warmups.isEmpty {
                    Button { showAddWarmup = true } label: {
                        Label("Add Warm-up", systemImage: "flame")
                    }
                } else {
                    ForEach(warmups) { ex in
                        ExerciseRow(exercise: ex, vm: vm, context: context)
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(warmups[i]) }
                        try? context.save()
                    }
                    Button { showAddWarmup = true } label: {
                        Label("Add More Warm-up", systemImage: "plus.circle.fill")
                    }
                }
            } header: { Text("Warm-up") }

            if entry.type == .weights {
                Section {
                    if mains.isEmpty {
                        Text("No exercises yet").foregroundStyle(.secondary)
                    } else {
                        // List inside section for reordering + delete
                        List {
                            ForEach(mains) { ex in
                                ExerciseRow(exercise: ex, vm: vm, context: context)
                            }
                            .onMove { src, dst in
                                // Map visible main indices to global indices
                                let overallSorted = entry.exercises.sorted { $0.orderIndex < $1.orderIndex }
                                let mainIndices = overallSorted.enumerated().filter { !$0.element.isWarmup }.map { $0.offset }
                                let srcOverall = IndexSet(src.map { mainIndices[$0] })
                                let dstOverall = (overallSorted.enumerated().filter { !$0.element.isWarmup })[dst].offset
                                vm.moveExercises(in: entry, from: srcOverall, to: dstOverall, context: context)
                            }
                            .onDelete { offsets in
                                for i in offsets { context.delete(mains[i]) }
                                try? context.save()
                            }
                        }
                        .frame(minHeight: 220)
                    }
                    HStack {
                        Button { showAddExercise = true } label: {
                            Label("Add Exercise", systemImage: "plus.circle.fill")
                        }
                        Spacer()
                        EditButton()
                    }
                } header: { Text("Exercises") }
            } else {
                Section {
                    Text("Exercises are available for Weights workouts.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Link Activity") {
                if let summary = linkedSummaryFromCache(entry) {
                    LinkedSummaryCard(summary: summary)

                    HStack {
                        Button(role: .destructive) {
                            unlinkHK(from: entry)
                        } label: {
                            Label("Unlink", systemImage: "link.slash")
                        }
                        Spacer()
                        Button {
                            showLinkSheet = true
                        } label: {
                            Label("Change…", systemImage: "arrow.triangle.2.circlepath")
                        }
                    }
                } else {
                    Button {
                        showLinkSheet = true
                    } label: {
                        Label("Link a Health Activity", systemImage: "link")
                    }
                }
            }
        }
        .navigationTitle(entry.workoutClass?.name ?? entry.type.display)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddWarmup) { AddExerciseSheet(entry: entry, asWarmup: true) }
        .sheet(isPresented: $showAddExercise) { AddExerciseSheet(entry: entry, asWarmup: false) }
        .sheet(isPresented: $showLinkSheet) {
            HealthWorkoutPickerSheet(entry: entry) { summary in
                linkHK(summary: summary, to: entry)
                showLinkSheet = false
            }
        }
        .onDisappear { try? context.save() }
    }


    private func linkedSummaryFromCache(_ w: MainWorkout) -> WorkoutSummary? {
        guard let id = w.hkWorkoutUUIDString,
              let raw = w.hkActivityTypeRaw,
              let start = w.hkStart,
              let end = w.hkEnd,
              let dur = w.hkDuration
        else { return nil }
        return WorkoutSummary(
            id: id,
            activityTypeRaw: raw,
            start: start,
            end: end,
            duration: dur,
            totalEnergyKcal: w.hkEnergyKcal,
            totalDistanceMeters: w.hkDistanceMeters,
            avgHeartRateBPM: w.hkAvgHeartRateBPM
        )
    }

    private func linkHK(summary: WorkoutSummary, to w: MainWorkout) {
        w.hkWorkoutUUIDString   = summary.id
        w.hkActivityTypeRaw     = summary.activityTypeRaw
        w.hkStart               = summary.start
        w.hkEnd                 = summary.end
        w.hkDuration            = summary.duration
        w.hkEnergyKcal          = summary.totalEnergyKcal
        w.hkDistanceMeters      = summary.totalDistanceMeters
        w.hkAvgHeartRateBPM     = summary.avgHeartRateBPM
        try? context.save()
    }

    private func unlinkHK(from w: MainWorkout) {
        w.hkWorkoutUUIDString   = nil
        w.hkActivityTypeRaw     = nil
        w.hkStart               = nil
        w.hkEnd                 = nil
        w.hkDuration            = nil
        w.hkEnergyKcal          = nil
        w.hkDistanceMeters      = nil
        w.hkAvgHeartRateBPM     = nil
        try? context.save()
    }
}


private struct ExerciseRow: View {
    let exercise: Exercise
    let vm: WorkoutDetailViewModel
    let context: ModelContext

    @State private var addingSet = false
    @State private var repsText = ""
    @State private var weightText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(exercise.name).font(.headline)
                Spacer()
                if exercise.isWarmup {
                    Text("Warm-up")
                        .font(.caption2)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }
                if let c = exercise.workoutClass {
                    Text(c.name).font(.caption).foregroundStyle(.secondary)
                }
            }

            if !exercise.sets.isEmpty {
                FlowSetsView(sets: exercise.sets)
            }

            if addingSet {
                HStack(spacing: 8) {
                    TextField("Reps", text: $repsText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 90)
                    TextField("Weight", text: $weightText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 110)
                    Button {
                        guard let reps = Int(repsText), reps > 0 else { return }
                        let w = Double(weightText)
                        vm.addSet(to: exercise, reps: reps, weight: w, context: context)
                        repsText = ""
                        weightText = ""
                        addingSet = false
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .imageScale(.large)
                    }
                    .buttonStyle(.plain)

                    Button {
                        repsText = ""
                        weightText = ""
                        addingSet = false
                    } label: {
                        Image(systemName: "xmark.circle")
                            .imageScale(.large)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Button {
                    addingSet = true
                } label: {
                    Label("Add Set", systemImage: "plus")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct FlowSetsView: View {
    let sets: [ExerciseSet]
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(sets.sorted { $0.index < $1.index }) { s in
                HStack(spacing: 8) {
                    Text("#\(s.index)")
                        .font(.caption2)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.gray.opacity(0.15))
                        .clipShape(Capsule())

                    Text("\(s.reps) reps").font(.caption)

                    if let w = s.weight {
                        Text("@ \(Int(w))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
            }
        }
    }
}


private struct LinkedSummaryCard: View {
    let summary: WorkoutSummary
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(activityName(summary.activityTypeRaw)).font(.headline)
                Spacer()
                Text(formatDuration(summary.duration)).font(.subheadline)
            }
            Text(summary.start, style: .date) + Text(" • ") + Text(summary.start, style: .time)
            HStack(spacing: 12) {
                if let d = summary.totalDistanceMeters, d > 0 {
                    Label(String(format: "%.2f km", d / 1000.0), systemImage: "map")
                        .font(.caption)
                }
                if let kcal = summary.totalEnergyKcal, kcal > 0 {
                    Label("\(Int(kcal)) kcal", systemImage: "flame")
                        .font(.caption)
                }
                if let hr = summary.avgHeartRateBPM, !hr.isNaN {
                    Label("\(Int(hr)) bpm", systemImage: "heart.fill")
                        .font(.caption)
                }
            }
            .foregroundStyle(.secondary)
        }
        .padding(10)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
