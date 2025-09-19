
# Udaan Mobile App Blueprint

## 1. Overview

Udaan is a mobile-first web app for athletes to record their batting/bowling videos, get instant AI-powered feedback on their technique, and track their performance on a leaderboard. The app is designed to work offline, with data syncing to Firebase when an internet connection is available.

## 2. Core Features

*   **User Authentication:** Google Sign-in and Email/Password authentication.
*   **Offline-First Video Analysis:** Athletes can record videos and get immediate feedback on their performance without an internet connection.
*   **Cloud Sync:** When online, the app syncs performance data, scores, and video URLs to Firebase.
*   **Performance Tracking:** Users can view their past performances and track their progress.
*   **Leaderboard:** A global leaderboard to rank athletes based on their scores for different activities.
*   **Multi-Sport Support:** The app is designed to be extensible to other sports and exercises.

## 3. Style and Design

*   **Theme:** A modern and clean sports theme with a green and white color palette.
*   **UI:** A minimalistic and intuitive user interface.
*   **Gamification:** Progress badges and streaks to motivate users.

## 4. Implemented Features

This document will be updated as features are implemented.

## 5. Current Plan

### Phase 1: Foundational Setup (Current)

*   **Dependencies:** Add necessary packages for camera, local database, and on-device ML.
*   **UI Scaffolding:** Create the basic UI for the home, profile, and leaderboard screens.
*   **Firebase Setup:** Ensure Firebase is correctly configured for Authentication, Firestore, and Storage.

### Phase 2: Core Functionality

*   **Camera Integration:** Implement video recording functionality.
*   **On-Device AI:**
    *   Integrate a pose detection model (e.g., MoveNet) with TFLite.
    *   Create a service to analyze video frames and classify cricket actions.
    *   Provide a score and feedback based on the analysis.
*   **Local Storage:**
    *   Set up a local database (using `sqflite`) to store video data and analysis results.
*   **Firebase Sync:**
    *   Implement logic to upload videos to Firebase Storage.
    *   Sync scores and video metadata to Firestore.

### Phase 3: Features and Polish

*   **Authentication:** Implement the complete user authentication flow.
*   **Leaderboard:** Build the leaderboard UI and fetch data from Firestore.
*   **Profile:** Create the user profile screen.
*   **Bonus Modules:** Implement jump height, sprint timer, and push-up/sit-up counters.
*   **UI/UX Refinements:** Polish the UI, add animations, and implement gamification elements.
