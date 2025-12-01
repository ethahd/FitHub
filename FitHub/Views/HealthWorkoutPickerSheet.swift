//
//  HealthWorkoutPickerSheet.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import SwiftUI
import SwiftData
import HealthKit

struct HealthWorkoutPickerSheet: View {
    let entry: MainWorkout             
    let onSelect: (WorkoutSummary) -> Void

    @State private var vm = WorkoutsViewModel()
    @State private var selectedHKActivityRaw: Int? = nil
    @State private var searchText: String = ""

   
    init(entry: MainWorkout, onSelect: @escaping (WorkoutSummary) -> Void) {
        self.entry = entry
        self.onSelect = onSelect
    }

    private var activityOptions: [HKWorkoutActivityType] = [
        .running, .walking, .cycling, .traditionalStrengthTraining, .swimming
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    Picker("Activity", selection: Binding(
                        get: { selectedHKActivityRaw },
                        set: { selectedHKActivityRaw = $0 }
                    )) {
                        Text("All").tag(Optional<Int>.none)
                        ForEach(activityOptions, id: \.rawValue) { t in
                            Text(activityName(Int(t.rawValue))).tag(Optional(Int(t.rawValue)))
                        }
                    }
                    .pickerStyle(.segmented)

                    TextField("Search workouts…", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: searchText) { _, new in vm.search = new }
                }
                .padding()

                Group {
                    if vm.loading {
                        ProgressView("Loading workouts…").frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let err = vm.errorMessage {
                        Text("Error: \(err)").foregroundStyle(.red)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        let items = vm.filteredSummaries()
                        if items.isEmpty {
                            Text("No recent workouts")
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            List(items) { s in
                                HStack {
                                    Button {
                                        onSelect(s)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(activityName(s.activityTypeRaw)).font(.headline)
                                            Text(s.start, style: .date) + Text(" ") + Text(s.start, style: .time)
                                                .font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                    .buttonStyle(.plain)

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text(formatDuration(s.duration))
                                        if let d = s.totalDistanceMeters, d > 0 {
                                            Text(String(format: "%.2f km", d/1000.0)).font(.caption)
                                        }
                                        if let hr = s.avgHeartRateBPM, !hr.isNaN {
                                            Text("\(Int(hr)) bpm").font(.caption)
                                        }
                                    }

                                    Button {
                                        onSelect(s)
                                    } label: { Image(systemName: "link") }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture { onSelect(s) }
                            }
                            .listStyle(.plain)
                            .refreshable { await vm.loadRecent() }
                        }
                    }
                }
            }
            .navigationTitle("Link Activity")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reload") { Task { await vm.loadRecent() } }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { /* dismissed by presenter sheet binding */ }
                }
            }
        }
        .task {
            await vm.requestHealthAuth()
            await vm.loadRecent()
            if let def = defaultHKActivity(for: entry.type) {
                selectedHKActivityRaw = Int(def.rawValue)
            } else {
                selectedHKActivityRaw = nil
            }
            vm.filterActivityRaw = selectedHKActivityRaw
        }
        .onChange(of: selectedHKActivityRaw) { _, new in vm.filterActivityRaw = new }
    }
}
