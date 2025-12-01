//
//  ProfileViewModel.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import Foundation
import SwiftData
import Observation

@Observable
final class ProfileViewModel {
    var search: String = ""

    func filteredTemplates(_ all: [Exercise], type: MainWorkoutType?) -> [Exercise] {
        let base = all.filter { $0.isTemplate && (type == nil || $0.type == type!) }
        let s = search.trimmingCharacters(in: .whitespaces)
        guard !s.isEmpty else { return base.sorted { $0.name < $1.name } }
        return base.filter { $0.name.localizedCaseInsensitiveContains(s) }
                   .sorted { $0.name < $1.name }
    }


    // PR + trends (weights only):
    // - Best single-set weight (PR)
    // - Best estimated 1RM using Epley: w * (1 + reps/30)
    // - 30-day total volume (sum of w*reps) vs previous 30 days
    struct PRSummary {
        let bestWeight: Double?
        let bestOneRM: Double?
        let vol30d: Double
        let volPrev30d: Double
    }

    func summarizePRs(for occurrences: [Exercise]) -> PRSummary {
        let allSets: [(date: Date, weight: Double?, reps: Int)] = occurrences.flatMap { ex -> [(Date, Double?, Int)] in
            guard let w = ex.workout else { return [] } // no workout link → no sets to count
            return ex.sets.map { set in (w.date, set.weight, set.reps) }
        }

        // PRs
        let bestWeight = allSets.compactMap { $0.weight }.max()
        let bestOneRM = allSets.compactMap { s -> Double? in
            guard let w = s.weight else { return nil }
            return w * (1.0 + Double(s.reps) / 30.0)
        }.max()

        // 30-day windows
        let now = Date()
        guard
            let d30 = Calendar.current.date(byAdding: .day, value: -30, to: now),
            let d60 = Calendar.current.date(byAdding: .day, value: -60, to: now)
        else {
            return PRSummary(bestWeight: bestWeight, bestOneRM: bestOneRM, vol30d: 0, volPrev30d: 0)
        }

        let vol30d = allSets
            .filter { $0.date > d30 && $0.date <= now }
            .reduce(0.0) { acc, s in acc + (s.weight ?? 0.0) * Double(s.reps) }

        let volPrev30d = allSets
            .filter { $0.date > d60 && $0.date <= d30 }
            .reduce(0.0) { acc, s in acc + (s.weight ?? 0.0) * Double(s.reps) }

        return PRSummary(bestWeight: bestWeight, bestOneRM: bestOneRM, vol30d: vol30d, volPrev30d: volPrev30d)
    }
}

