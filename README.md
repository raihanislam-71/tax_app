# TaxRelief GPT (`tax_app`)

A Flutter mobile application for AI-powered tax assistance, document management, faxing, and tax service discovery, built with a feature-based **MVC** architecture using **GetX**.

## Features

- **Authentication & Security:** Registration, email OTP verification, login, password reset, and token-based session management.
- **AI Tax Assistant:** Real-time AI chat, new chat sessions, and conversation history.
- **Documents & Fax:** File picking, document management, fax sending, and fax history tracking.
- **Tax Services & Articles:** Explore tax services (with map & location support) and read tax-related articles.
- **Account & Support:** User profile, subscription plans, notifications, help/FAQs, contact support, privacy policy, and terms & conditions.

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.14.0`)
- **State Management & Routing:** GetX (`get`) with `GetBuilder`
- **Architecture:** Feature-based Modular MVC (`views`, `controllers`, `models`, `bindings`)
- **Networking & Storage:** `http`, `shared_preferences`, `logger`
- **Maps & Utilities:** `flutter_map`, `latlong2`, `geolocator`, `file_picker`, `url_launcher`

## Project Structure

```text
lib/
├── core/
│   ├── constants/      # API endpoints, assets, colors, text styles
│   ├── controllers/    # Global app controller
│   ├── network/        # API client, logger, token storage
│   ├── theme/          # App theme configuration
│   ├── utils/          # Validators, snackbars, PDF & media helpers
│   └── widgets/        # Reusable UI components
├── modules/            # Feature modules (home, ai_chat, documents, fax, etc.)
├── routes/             # App routes and GetX pages
├── AppBinding.dart     # Initial dependency bindings
└── main.dart           # App entry point
```

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure API Base URL:**
   Update `ApiEndpoints.baseUrl` in `lib/core/constants/api_endpoints.dart` if needed.

3. **Run the app:**
   ```bash
   flutter run
   ```
