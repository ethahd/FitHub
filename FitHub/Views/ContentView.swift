//
//  ContentView.swift
//  FitHub
//
//  Created by Ethan Ahdout on 11/10/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            WorkoutListView()
                .tabItem { Label("Workouts", systemImage: "figure.strengthtraining.traditional") }

            ProfileView() // now takes no arguments
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
    }
}
