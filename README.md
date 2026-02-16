# CW1 Counter & Toggle

A Flutter app that combines a counter with an image toggle, featuring scale-up enhancements and state persistence.

## Features

### Counter with Multi-Step Controls
- Step selector with +1, +5, and +10 options
- Counter increments by the selected step size

### Goal Meter
- Set a target goal via the flag icon in the app bar
- Progress bar tracks your count toward the goal
- Celebration dialog appears when the goal is reached

### Image Toggle
- Cross-fade animation between two images
- Tap "Toggle Image" to switch

### Dark/Light Theme
- Toggle between dark and light mode via the app bar icon

### Advanced State Persistence (Graduate Task)
- Counter value and image state are saved using `SharedPreferences`
- State restores automatically on app restart
- Reset button with confirmation dialog clears all saved data

## Setup

1. Add dependency in `pubspec.yaml`:
   ```yaml
   dependencies:
     shared_preferences: ^2.2.2
   ```

2. Run:
   ```bash
   flutter pub get
   ```

3. Place your images in the `assets/` folder as `image1.png` and `image2.png`.

4. Register assets in `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/sun.png
       - assets/moon.png
   ```

5. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
  main.dart        
assets/
  sun.png       # First toggle image
  moon.png       # Second toggle image
```

## Dependencies

- [shared_preferences](https://pub.dev/packages/shared_preferences) — Local key-value storage for state persistence