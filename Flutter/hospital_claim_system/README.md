# Hospital Insurance Claim Management System

A production-ready Flutter Web application designed for hospitals to manage insurance claims efficiently.

## 🚀 Live Demo
[Deploy to Vercel to see live link]

## 📌 Project Overview
The system allows hospitals to:
- Manage patient insurance claims.
- Track financial details (Bills, Advances, Settlements).
- Monitor claim status through a structured workflow.
- View a comprehensive dashboard with real-time analytics.

## 🛠 Tech Stack
- **Framework**: Flutter (Web & Mobile)
- **State Management**: [Riverpod](https://riverpod.dev/) (Robust, testable, and scalable)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router) (Declarative routing)
- **Calculations**: Business logic encapsulated in Domain Models.

## 📂 Folder Structure (Clean Architecture)
```text
lib/
├── core/               # App-wide constants, styling, and utilities
│   ├── theme/          # Centralized AppTheme (Colors, Typography)
│   └── constants/      # Shared strings and numeric constants
├── domain/             # Core Business Logic (Framework independent)
│   └── models/         # Claim and Bill data structures + Calculation logic
├── data/               # Data Layer
│   └── services/       # Mock/Local data services (Ready for API integration)
├── presentation/       # UI Layer
│   ├── providers/      # Riverpod ViewModels / State Notifiers
│   ├── screens/        # Feature-specific pages (Dashboard, Form, Details)
│   └── widgets/        # Reusable UI components
└── main.dart           # App Entry point & Routing configuration
```

## 🧮 Calculation Logic
The application automatically manages financial balances within the `Claim` model:
- **Total Billing**: Sum of all dynamic bill items added to a claim.
- **Pending Balance**: Calculated as `Total Billing - Advances - Settlements`.
- **Status Transitions**: Changes in settlements automatically move claims to "Partially Settled" or "Approved" based on business rules.

## 🚢 Deployment to Vercel

1. **Prerequisite**: Ensure Flutter is installed and configured for web.
2. **Build the Project**:
   ```bash
   flutter build web --release
   ```
3. **Install Vercel CLI**:
   ```bash
   npm i -g vercel
   ```
4. **Deploy**:
   ```bash
   vercel
   ```
   Select the `build/web` directory when prompted for the public directory.

---

## 👨‍💻 Setup for Development
1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run -d chrome` to launch the web application.
