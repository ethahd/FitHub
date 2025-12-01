# 🏋 FitHub

***FitHub.*** is an app that gives you the power to effectively and intuitively log your workouts and progression. You can create workouts that link to activities logged from the native Fitness app and pull data like heart rate and time, and create your own workout exercise types with custom fields like weight or sets/reps. 

---

## 📸 Screenshots / Videos

| Workouts View | Add Exercise | Profile |
|----------------|-----------|--------|


---

## Purpose

***FitHub.*** encourages users to log and track their progress with physcial acitvity and recovery to help them meet their atheltic goals. Instead of messy notepads and excel sheets, a simple and intuitive interface promotes an organized and effective way to review their history and plan their future. 

***Say*** you are working towards a new bench press PR, or getitng faster in the 5K distance. Programming your workouts to achieve these goals gets messy with numerous kinds of workouts and exercises, and ensuring improvement is just as nasty. **FitHub** lets you create your own models and intuitively view your history by workout. 

---

## Tools & Technologies

- **SwiftUI** – Manage UI with views
- **SwiftData** – Enable persistent local storage of models and workouts (after app close)
- **HealthKit** – Fetching workouts created with the native iPhone or Apple Watch fitness apps
- **Xcode + iOS Simulator** – Development environment

---

## Features

✅ Modular SwiftUI components  

✅ Default workout and exercise models 

✅ Model templates with an expandable database 

✅ Intuitive filtering and historical performance views


---

## Challenges & Lessons Learned

- Structuring models and co-dependence relationships for querying
- Parsing HK data and classifying workout types
- Creating model templates for an expandable database 
- Determing when to use `@Query`, `@State`, `@ObservedObject`, and `@Binding` properties to manage dynamic updates from different areas of app  

---

## Future Goals

- Accesibility support
- Add a user setting tab to allow the user to:

  Choose units of display (miles, kilometers, lbs, kgs, etc.)

  Add personal profile information
- Fetching and computing advanced metrics and handling errors for missing data
- Add detailed and comprehensive statistics and visuals

  Routes for outdoor workouts with weather information

  Charts for heart rate, pace, cadence, etc.

  Compute exertion scores based on heart rate, sets performed, weight, etc. 

  Add warmup templates for easy access and injection
- Add support for more workout types, with main workout templates

  More uncommon workouts (like Pickleball, rowing) support and workout classes like interval runs at a track; 
  Progress for these particular custom workouts
- Progress/Gamification

  Awards for PR's, notifications for progress, competition with friends. 
- Polish UI flow

  Allow user to create account

  Add a welcome screen

  More intuitive app navigation and list views that show important info upfront


