# Rabbit Track — Complete Assignments Folder

**Student:** Sardar Muhammad Hamza  
**Registration:** Sp24-bcs-182  
**Course:** CSC303 — Mobile Application Development

This folder brings the Rabbit Track Flutter application and its Assignment 2, 3, and 4 materials together in one place.

## What's inside

- `lib/`, `assets/`, `android/`, and `web/` — Flutter application source and resources
- `Assignment 2 Screen Plan.docx` — Assignment 2 design plan
- `Assignment 3 Brief.pdf` and `GroupNo_A3.zip` — Assignment 3 requirements and project archive
- `Assignment 4 Brief.pdf`, `Assignment 4 Report.docx`, and `GroupNo_A4.zip` — Assignment 4 materials
- `Reports/` — detailed Assignment 3 and 4 progress reports and answers
- `screenshots/` — interface illustrations used in the reports
- `firestore.rules` and `firebase.json` — Firebase project configuration files

## Open and run

Open this folder in VS Code, then run:

```powershell
flutter pub get
flutter run
```

Choose a connected Android device or emulator when Flutter asks. The source includes Firebase client configuration for project `rabbit-track-android`.

## Firebase setup status

The Firebase client configuration is present for `rabbit-track-android`. Cloud Firestore was created in `asia-south1` (Mumbai) in production mode, and the owner-only rules in `firestore.rules` were published. Email/Password sign-in is enabled. The Auth account and matching `/users/{uid}` profile are present; a password reset email was sent so the account owner can choose a private password. The profile's farm is still unset until the owner completes farm setup in the app. The assignment reports were prepared before this console check; their screenshots are illustrative previews, not live database evidence.

To inspect the account, open Firebase Console → **Authentication → Users**. To inspect its profile, open **Firestore Database → Data → users**. The document ID is the Firebase Auth UID.

## Demo account and password handling

The app creates a matching `/users/{uid}` profile and farm when a new user registers. Firebase Authentication manages passwords; never put a real password in this README, source code, or GitHub. The current account's reset email was sent to its registered email address. For later changes, use the app's **Forgot password** flow.

## Motion and transitions

The dashboard uses staggered fade-and-rise entrances for financial summaries, rabbit statistics, and quick actions. Rabbit cards also use shared-element transitions into their detail views, and the bottom navigation animates its selected state.

## GitHub

Repository: https://github.com/hamzakarlal/Rabbit-Track01  
Working branch: `codex/assignment-final-4`

## Sample farm data

After signing in and completing farm setup, the dashboard loads sample records
for a new empty farm. You can also load them from Settings. The sample set
covers rabbits, cages, breeding, kindling, health, vaccinations, feeding,
expenses, inventory, sales and notifications. Loading again fills missing
sample records and preserves edits to records that already exist.

The data is written to the signed-in user's farm in Cloud Firestore. An
internet connection and a working Firebase project are required. If loading
fails partway through, use Settings to retry. Each completed group is retained.
