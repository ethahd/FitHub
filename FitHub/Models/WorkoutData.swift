//
//  WorkoutData.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import SwiftUI
import Foundation

struct WorkoutSummary: Identifiable, Hashable {
    let id: String             // HKWorkout.uuid.uuidString
    let activityTypeRaw: Int
    let start: Date
    let end: Date
    let duration: TimeInterval
    let totalEnergyKcal: Double?
    let totalDistanceMeters: Double?
    let avgHeartRateBPM: Double?
}
