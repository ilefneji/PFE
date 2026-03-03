# Construction Management Software

![Construction](https://github.com/medaliadweni/cc/blob/main/Vectary%20texture.png?raw=true)

## Overview

A comprehensive Flutter-based construction management software designed to streamline project management, team collaboration, and resource tracking in the construction industry.

## Tech Stack

- **Flutter Version:** [3.19.3](https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.19.3-stable.zip)
- **API Documentation:** [Swagger API](https://construction.zetabox.tn/api/)
- **State Management:** GetX
- **Architecture:** Clean Architecture with MVVM pattern

## Features

- 👥 User Management
  - User authentication and authorization
  - Role-based access control
  - Profile management
  
- 📋 Project Management
  - Create and manage construction projects
  - Track project progress
  - Milestone management
  
- 📊 Resource Management
  - Track materials and equipment
  - Manage inventory
  - Resource allocation

## Getting Started

### Prerequisites

- Flutter SDK (3.19.3 or higher)
- Dart SDK
- Android Studio / VS Code
- Git

### Installation

1. Clone the repository:
   ```bash
   git clone [repository-url]
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Core Components

### CustomStepper Widget

A custom stepper widget for guiding users through multi-step processes.

```dart
CustomStepper(
  isLoading: controller.isLoading,
  steps: [
    _step1(),
    _step2(),
  ],
  onFinish: () => controller.addProject(context: context),
  successMessage: 'Project modified successfully.',
  redirectRoute: AppRoutes.HOME,
  isComplete: controller.isComplete,
)
```

#### Properties

- `isLoading`: RxBool indicating loading state during backend operations
- `steps`: List of CustomStepWidget objects representing each step
- `onFinish`: Callback triggered when all steps are completed
- `successMessage`: Success message displayed upon completion
- `redirectRoute`: Navigation route after process completion
- `isComplete`: Boolean indicating process completion status

### CustomAutocomplete Widget

An enhanced autocomplete input widget with features like:
- Email and name-based search
- User creation capability
- Validation and error handling
- Customizable UI elements

## Project Structure

```
lib/
├── app/
│   ├── core/
│   │   ├── config/
│   │   ├── widgets/
│   │   └── helpers/
│   ├── features/
│   │   ├── home/
│   │   ├── login/
│   │   └── project/
│   └── routes/
└── main.dart
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, please contact [support@zetabox.tn](mailto:support@zetabox.tn) or open an issue in the repository.
