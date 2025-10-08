
# Project Blueprint

## Overview

This document outlines the style, design, and features of the Flutter application. It serves as a single source of truth for the project's current state and future development.

## Style and Design

- **Theme:** Material 3 design with a consistent color scheme and typography for both light and dark modes.
- **Color Scheme:** Generated from a seed color (`Colors.deepPurple`) to ensure a harmonious and accessible palette.
- **Typography:** Custom fonts from `google_fonts` (`Oswald`, `Roboto`, `Open Sans`) for a unique and readable text hierarchy.
- **Layout:** Clean, spacious, and visually balanced layouts that are mobile-responsive.
- **Theme Toggle:** A theme provider allows users to switch between light and dark themes.

## Implemented Features

- **Authentication:**
    - User sign-in with Firebase Authentication (Email/Password).
    - Automatic redirection based on authentication state (users are sent to the sign-in screen if not logged in, and to the dashboard if they are).
- **Routing:**
    - Declarative navigation implemented using the `go_router` package.
    - Routes are defined for sign-in, dashboard, video gallery, and analysis screens.
- **Video Analysis:**
    - Users can upload a video from their gallery or select one from the app's gallery.
    - The app analyzes the video using a pose detection model.
    - It provides a score and feedback on the user's performance.
- **Dashboard:**
    - A central screen for users to access the app's features.
- **Theming:**
    - Centralized theme management in `main.dart`.
    - Implemented a `ThemeProvider` to allow users to toggle between light and dark themes.

## Disk Cleanup

- Performed `flutter clean` to remove Flutter-specific build artifacts.
- Removed `ios/Runner.xcodeproj/project.xcworkspace`, `ios/Runner.xcworkspace`, `macos/Runner.xcodeproj/project.xcworkspace`, `macos/Runner.xcworkspace`, and `build` directories.
- Removed `android/.gradle` and `android/build` directories.
- Removed `ios/build` directory.
