//
//  HealthKitService.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

// Services/HealthKitService.swift
import Foundation
import HealthKit

final class HealthKitService {
    static let shared = HealthKitService()
    private let store = HKHealthStore()

    // MARK: Authorization
    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let readTypes: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.quantityType(forIdentifier: .distanceCycling)!
        ]
        try await store.requestAuthorization(toShare: [], read: readTypes)
    }

    // MARK: Fetch recent workouts
    func fetchRecentWorkouts(days: Int = 14) async throws -> [HKWorkout] {
        let type = HKObjectType.workoutType()
        let start = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())

        return try await withCheckedThrowingContinuation { cont in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            let q = HKSampleQuery(sampleType: type,
                                  predicate: predicate,
                                  limit: HKObjectQueryNoLimit,
                                  sortDescriptors: [sort]) { _, samples, error in
                if let error { cont.resume(throwing: error) }
                else { cont.resume(returning: (samples as? [HKWorkout]) ?? []) }
            }
            self.store.execute(q)
        }
    }

    // MARK: Summarize one workout into display-friendly fields
    func summarize(workout: HKWorkout) async -> WorkoutSummary {
        let id = workout.uuid.uuidString
        let activity = Int(workout.workoutActivityType.rawValue)  // UInt -> Int
        let start = workout.startDate
        let end = workout.endDate
        let duration = workout.duration

        // Prefer Statistics queries for portability (avoids macOS deprecation warnings)
        let energyKcal = (try? await sumQuantity(.activeEnergyBurned, in: workout)) ?? nil

        // Distance: use workout.totalDistance if present, else compute from samples
        var distanceMeters = workout.totalDistance?.doubleValue(for: .meter())
        if distanceMeters == nil {
            if workout.workoutActivityType == .running || workout.workoutActivityType == .walking {
                distanceMeters = try? await sumQuantity(.distanceWalkingRunning, in: workout)
            } else if workout.workoutActivityType == .cycling {
                distanceMeters = try? await sumQuantity(.distanceCycling, in: workout)
            }
        }

        // Average heart rate from samples
        let avgHR = try? await averageHeartRate(in: workout)

        return WorkoutSummary(
            id: id,
            activityTypeRaw: activity,
            start: start,
            end: end,
            duration: duration,
            totalEnergyKcal: energyKcal,
            totalDistanceMeters: distanceMeters,
            avgHeartRateBPM: avgHR
        )
    }

    // MARK: - Helpers (statistics queries)
    private func sumQuantity(_ id: HKQuantityTypeIdentifier, in workout: HKWorkout) async throws -> Double {
        let type = HKObjectType.quantityType(forIdentifier: id)!
        return try await withCheckedThrowingContinuation { cont in
            let pred = HKQuery.predicateForSamples(withStart: workout.startDate, end: workout.endDate)
            let unit: HKUnit = (id == .activeEnergyBurned) ? .kilocalorie() : .meter()
            let q = HKStatisticsQuery(quantityType: type,
                                      quantitySamplePredicate: pred,
                                      options: .cumulativeSum) { _, stats, _ in
                let val = stats?.sumQuantity()?.doubleValue(for: unit)
                cont.resume(returning: val ?? 0)
            }
            store.execute(q)
        }
    }

    private func averageHeartRate(in workout: HKWorkout) async throws -> Double {
        let type = HKObjectType.quantityType(forIdentifier: .heartRate)!
        return try await withCheckedThrowingContinuation { cont in
            let pred = HKQuery.predicateForSamples(withStart: workout.startDate, end: workout.endDate)
            let q = HKStatisticsQuery(quantityType: type,
                                      quantitySamplePredicate: pred,
                                      options: .discreteAverage) { _, stats, _ in
                let bpm = stats?.averageQuantity()?.doubleValue(for: HKUnit(from: "count/min"))
                cont.resume(returning: bpm ?? .nan)
            }
            store.execute(q)
        }
    }
}
