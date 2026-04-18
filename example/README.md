# GoCaptcha Flutter Example

This example app demonstrates how to use the `go_captcha_flutter` package.

## Run the example

### Before the first run

If this is your first time running the example, initialize the platform folders first:

```bash
cd example
flutter create .
flutter pub get
```

### Start the app

```bash
flutter run
```

Or target a specific platform:

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome

# macOS
flutter run -d macos
```

## What is included

The sample app demonstrates all four captcha modes:

1. **Click** - click captcha
2. **Slide** - slider captcha
3. **SlideRegion** - free-move puzzle captcha
4. **Rotate** - rotation captcha

Each demo includes the full interaction flow:
- loading captcha assets
- handling user interaction
- processing verification results
- refreshing and closing the widget

## Notes

- The sample uses API endpoints provided by the local example service.
- Make sure a device or simulator is available before running the app.
- Web builds require network access to fetch any remote assets used by the example.
