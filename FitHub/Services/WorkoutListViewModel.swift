//
//  WorkoutListViewModel.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import Foundation
import SwiftData
import Observation

@Observable
final class WorkoutListViewModel {
    var error: String?

    func seedIfNeeded(_ context: ModelContext) {
        Seeder.ensureDefaults(in: context)
    }

    func delete(_ context: ModelContext, entries: [MainWorkout], at offsets: IndexSet) {
        for i in offsets { context.delete(entries[i]) }
        try? context.save()
    }
}
