//
//  WorkoutsViewModel.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//


import Foundation
import Observation

@Observable
final class WorkoutsViewModel {
    private let hk = HealthKitService.shared

    var loading = false
    var errorMessage: String?
    var summaries: [WorkoutSummary] = []

    var search: String = ""
    var filterActivityRaw: Int? // when set, show only that activity type

    func requestHealthAuth() async {
        do {
            try await hk.requestAuthorization()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadRecent(days: Int = 14) async {
        loading = true
        errorMessage = nil
        do {
            let wos = try await hk.fetchRecentWorkouts(days: days)
            // Summarize concurrently but in-order
            var results: [WorkoutSummary] = []
            for w in wos {
                let s = await hk.summarize(workout: w)
                results.append(s)
            }
            summaries = results
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    

    func filteredSummaries() -> [WorkoutSummary] {
        var list = summaries
        if let raw = filterActivityRaw {
            list = list.filter { $0.activityTypeRaw == raw }
        }
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            list = list.filter { activityName($0.activityTypeRaw).localizedCaseInsensitiveContains(q) }
        }
        return list
    }
}
