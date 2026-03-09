# 🧮 Calculator

A feature-rich calculator app built with **Flutter**, supporting basic arithmetic operations, calculation history, and dark/light theme toggling.

## ✨ Features

- Basic arithmetic: addition, subtraction, multiplication, and division
- Real-time expression display
- Calculation history with the ability to clear it
- Dark / Light theme toggle
- Error handling (e.g. division by zero, invalid operations)
- Responsive button layout

## 📁 Project Structure

```
lib/
├── main.dart                  # App entry point, theme management
├── enum/
│   └── operation.type.dart    # Enum for operation types (+, -, *, /)
├── pages/
│   ├── calculator.page.dart   # Main calculator screen
│   └── historic.page.dart     # Calculation history screen
└── widgets/
    └── button.widget.dart     # Reusable calculator button widget
```

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (>= 3.0)
- Dart SDK (included with Flutter)

### Running the app

```bash
flutter pub get
flutter run
```

## 🛠️ Built With

- [Flutter](https://flutter.dev/) - UI framework
- [Dart](https://dart.dev/) - Programming language
- Material 3 design system

## 📱 Supported Platforms

- Android
- iOS
- Web
- Linux
- macOS
- Windows
