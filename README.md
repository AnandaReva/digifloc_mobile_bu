# digifloc_mobile_service

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.



## Structure
lib/
│
├── core/
│   ├── error/          # Exception, failure, error handling
│   ├── usecases/       # Base usecase (command-query separation)
│   └── utils/          # Helper, constants, extensions
│
├── features/           # Dipisah per fitur (misalnya: auth, todo, profile)
│   └── auth/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── auth_remote_data_source.dart
│       │   │   └── auth_local_data_source.dart
│       │   ├── models/         # DTO/Model dari API atau DB
│       │   └── repositories/   # Implementasi repository
│       │
│       ├── domain/
│       │   ├── entities/       # Entity murni (business object)
│       │   ├── repositories/   # Abstraksi repository (interface)
│       │   └── usecases/       # Usecase (Login, Register, dll.)
│       │
│       ├── presentation/
│       │   ├── bloc/ | cubit/  # State management
│       │   ├── pages/          # UI screen
│       │   └── widgets/        # Widget kecil reusable
│
├── injection_container.dart    # Service locator (GetIt/Koin/Provider)
└── main.dart
