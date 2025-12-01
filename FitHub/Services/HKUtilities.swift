//
//  HKUtilities.swift
//  FitHub
//
//  Created by Ethan Ahdout on 12/1/25.
//

import Foundation
import HealthKit


public func formatDuration(_ t: TimeInterval) -> String {
    let h = Int(t) / 3600
    let m = (Int(t) % 3600) / 60
    let s = Int(t) % 60
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, s)
                 : String(format: "%d:%02d", m, s)
}

public func activityName(_ raw: Int) -> String {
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

func defaultHKActivity(for mainType: MainWorkoutType) -> HKWorkoutActivityType? {
    switch mainType {
    case .running: return .running
    case .cycling: return .cycling
    case .weights: return .traditionalStrengthTraining
    case .sauna:   return nil // no direct HK activity; allow "All"
    }
}
