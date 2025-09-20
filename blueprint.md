# Udaan - Cricket AI Coach

## Overview

Udaan is a mobile application that uses AI to analyze a user's cricket batting form and provide feedback. The user can upload a video of their batting, and the app will use pose detection to analyze their form, providing a score and detailed feedback without freezing the app.

## Features

*   **Video Upload:** Users can upload a video of their batting from their device's gallery.
*   **Video Playback:** The uploaded video is played back to the user.
*   **AI Analysis:** The app uses Firebase ML Kit's Pose Detection to analyze the user's form.
*   **Non-Blocking Analysis:** The video analysis is performed in the background using a separate `Isolate`, ensuring the app's UI remains smooth and responsive even during intensive processing.
*   **Frame-by-Frame Analysis:** The app extracts frames from the video and analyzes each frame to understand the user's motion.
*   **Scoring and Feedback:** The user is provided with a comprehensive score and detailed feedback on their form based on multiple metrics, including elbow angle, knee angle, and back straightness.
*   **Pose Visualization:** The detected pose is drawn on top of the video, and the user can scrub through the frames to see how their pose changes.
*   **Detailed Feedback:** The app presents a detailed breakdown of the feedback, with each metric and its corresponding feedback displayed separately.

## Design

*   **Theme:** The app uses a dark theme with green accents to create a modern and sporty feel.
*   **Font:** The app uses the Roboto font.
*   **Layout:** The app has a simple, single-screen layout that is easy to navigate.

## Current State

The app's core functionality is complete. Following a major refactoring, the video analysis process has been moved from the main UI thread to a background `Isolate`. This crucial change has resolved previous issues with application freezes ("Application Not Responding" errors) and crashes, resulting in a significantly more stable and robust user experience. The app now correctly analyzes batting form, provides a score and feedback, and allows for visual inspection of the pose, all while maintaining a responsive interface. The user experience is further enhanced by a polished dark theme and the inclusion of the 'Udaan' brand logo.

## Next Steps

*   **User Accounts:** Allow users to create accounts to save their analysis history.
*   **Drills and Recommendations:** Provide users with personalized drills and recommendations based on their analysis.
*   **Social Sharing:** Allow users to share their analysis and progress with their friends and coaches.

## Current Task: Detailed Feedback UI

I have updated the `AnalysisScreen` to display the detailed feedback for each metric (elbow angle, knee angle, and back straightness) in a clear and organized manner. This helps the user to better understand their strengths and weaknesses and how to improve their form. The core analysis and feedback features are now complete.
