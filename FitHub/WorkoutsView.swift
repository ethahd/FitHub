//
//  WorkoutsView.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import SwiftUI
import HealthKit
import Observation

// Helper: format a TimeInterval as mm:ss or h:mm:ss
private func formatDuration(_ t: TimeInterval) -> String {
    let h = Int(t) / 3600
    let m = (Int(t) % 3600) / 60
    let s = Int(t) % 60
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, s)
                 : String(format: "%d:%02d", m, s)
}

// Helper: map HKWorkoutActivityType to a display name
private func activityName(_ raw: Int) -> String {
    guard let type = HKWorkoutActivityType(rawValue: UInt(raw)) else { return "Workout" }
    switch type {
    case .running: return "Running"
    case .walking: return "Walking"
    case .cycling: return "Cycling"
    case .traditionalStrengthTraining: return "Strength"
    case .yoga: return "Yoga"
    default: return String(describing: type)
    }
}

struct WorkoutsView: View {
    @State private var vm = WorkoutsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.loading {
                    ProgressView("Loading workouts…")
                } else if let err = vm.errorMessage {
                    Text("Error: \(err)").foregroundStyle(.red)
                } else if vm.summaries.isEmpty {
                    VStack(spacing: 8) {
                        Text("No recent workouts").font(.headline)
                        Text("Pull to refresh or add a workout in the Health app.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } else {
                    List(vm.summaries) { s in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(activityName(s.activityTypeRaw)).font(.headline)
                                Text(s.start, style: .date) + Text(" ") + Text(s.start, style: .time)
                                    .font(.caption).foregroundStyle(.secondary)
                            }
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
                        }
                    }
                    .refreshable { await vm.loadRecent() }
                }
            }
            .navigationTitle("Recent Workouts")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reload") { Task { await vm.loadRecent() } }
                }
            }
        }
        .task {
            await vm.requestHealthAuth()
            await vm.loadRecent()
        }
    }
}

#Preview {
    WorkoutsView()
}

