//
//  WorkoutsViewModel.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import Foundation
import Observation

@Observable
final class WorkoutsViewModels {
    var summaries: [WorkoutSummary] = []
    var loading = false
    var errorMessage: String? = nil
    
    func requestHealthAuth() async {
        do { try await HealthKitService.shared.requestAuthorization() }
        catch { await MainActor.run { self.errorMessage = error.localizedDescription } }
    }
    
    func loadRecent() async {
        await MainActor.run { self.loading = true }
        defer { Task { await MainActor.run { self.loading = false } } }
        
        do {
            let workouts = try await HealthKitService.shared.fetchRecentWorkouts()
            let summarized = try await withThrowingTaskGroup(of: WorkoutSummary.self) { group -> [WorkoutSummary] in
                for wk in workouts { group.addTask { await HealthKitService.shared.summarize(workout: wk) } }
                var out: [WorkoutSummary] = []
                for try await s in group { out.append(s) }
                return out.sorted { $0.start > $1.start }
            }
            await MainActor.run { self.summaries = summarized }
        } catch {
            await MainActor.run { self.errorMessage = error.localizedDescription }
        }
    }
}
