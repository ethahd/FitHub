//
//  SyncService.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import SwiftUI
import Foundation
import HealthKit

final class SyncService {
    private let store = HKHealthStore()

    func startObserving(onChange: @escaping () -> Void) {
        let type = HKObjectType.workoutType()
        let obs = HKObserverQuery(sampleType: type, predicate: nil) { _, _, error in
            guard error == nil else { return }
            // HealthKit notifies your app that workouts changed; trigger a refresh.
            onChange()
        }
        store.execute(obs)
    }
}
