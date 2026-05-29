# CalorIQ

CalorIQ is an AI-powered meal planner and macro tracker built with Flutter.
It helps users set up a personal nutrition profile, estimate daily calorie targets,
generate meal plans with Gemini, and log meals locally for offline tracking.

## What It Does

- Collects user onboarding details like name, age, weight, height, and fitness goal
- Calculates daily calorie targets and macro goals from the profile
- Generates 7-day meal plans with Gemini AI
- Estimates calories and macros for manually entered meals
- Stores meal logs locally with `shared_preferences`
- Shows progress charts for calories and weekly macros
- Uses a bottom navigation layout for Home, Meal Plan, Log, and Progress

## Features

- Material 3 UI with a green and white theme
- Onboarding flow on first launch only
- AI meal-plan generation using `google_generative_ai`
- AI meal macro estimation for manual meal entries
- Donut and bar charts using `fl_chart`
- Local offline-first meal logging
- Persistent app state with `provider`

## Project Status

CalorIQ is still in active development and not yet feature-complete.
Some UI flows, AI responses, and nutrition calculations may still change as the app evolves.

## Setup

1. Open the Flutter project in VS Code or Android Studio.
2. Add your Gemini API key in `lib/config.dart`.
3. Run the app with `flutter run`.

## Notes

- The app name in this repository is CalorIQ.
- `lib/config.dart` should not be committed with a real API key.
- The app is designed to keep meal logging working even when AI features are unavailable.
