# QuoteVault apk - https://drive.google.com/file/d/1Fu1phUQpzyzcjF-PhYS7RnNC8X_iMVa6/view?usp=drivesdk

QuoteVault is a Flutter app for discovering, collecting, and personalizing quotes with user accounts, cloud sync, and daily inspiration.

## Feature Overview

- **Authentication & User Accounts** (Supabase Auth)
  - Email/password sign up, login, logout
  - Password reset flow
  - User profile (name, avatar)
  - Session persistence

- **Quote Browsing & Discovery** (Supabase Database)
  - Home feed with paginated/infinite-scroll quotes
  - Browse by category (Motivation, Love, Success, Wisdom, Humor)
  - Search by keyword and filter by author
  - Pull-to-refresh, loading, and empty states

- **Favorites & Collections** (Supabase Database)
  - Favorite quotes and view them in a dedicated screen
  - Create custom collections (e.g., "Morning Motivation", "Work Quotes")
  - Add/remove quotes from collections
  - Cloud-synced favorites across devices

- **Daily Quote & Notifications** coming soon
  - Quote of the Day on the home screen
  - Daily rotation logic
  - Local push notification with configurable time per user

- **Sharing & Export**
  - Share quotes as text via the system share sheet
  - Generate shareable quote cards with multiple styles
  - Save quote cards as images

- **Personalization & Settings**
  - Dark/light mode
  - Additional accent themes
  - Adjustable font size
  - Settings persisted locally and synced to user profile

- **Home Screen Widget**
  - Displays current Quote of the Day
  - Updates daily and opens the app to that quote

## Getting Started

### Prerequisites

- Flutter SDK installed
- Android/iOS tooling set up (Android Studio / Xcode)
- A Supabase project with Auth and Database enabled

### Setup

1. Clone this repository. add .env https://drive.google.com/file/d/1oX-CFfmFIHcN5l6IGyeZYkjTOrCro6AU/view?usp=drivesdk
2. Run `flutter pub get`.
3. Configure Supabase environment variables / config in the app (to be added in subsequent steps).
4. Run the app:
   - `flutter run` (for a connected device or emulator).

Further documentation and detailed setup instructions will be added as the Supabase schema and notification/widget integrations are implemented.
