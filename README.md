<img width="627" height="876" alt="Login" src="https://github.com/user-attachments/assets/bc3c8842-c714-45ed-b35b-91f1b9c1f2ec" /># MedEase — Healthcare Appointment & Wellness App

**MedEase** is a Flutter mobile application designed to help patients find doctors, book and manage appointments, and keep track of their daily health metrics in one place.

## Features

- **Secure Login Screen:** Username and password validation, show/hide password, loading indicator, forgot-password dialog, and account creation dialog.
- **Home Dashboard:** Daily wellness tip (refreshable, with Read more), search bar, quick actions, upcoming appointments, and a notifications sheet with a badge counter.
- **Health Metrics Tracker:** Heart rate, steps, and sleep cards. Tap any card to update its value.
- **Explore Doctors:** Search by name or specialty, filter with specialty chips, mark favorites, view doctor details, and book directly.
- **Full Appointment CRUD:** Add, view, edit, and delete appointments using a doctor dropdown with date and time pickers. Delete by button or swipe, with a confirmation dialog.
- **Pharmacy & Lab Tests:** Searchable service lists with a Schedule button for each item.
- **Chat Support:** Quick-reply chips, typing indicator, and automatic replies to common questions.
- **Profile & Settings:** Edit name, view appointment count, toggle reminders, switch to dark mode, and log out.
- **Local Data Persistence:** Uses `shared_preferences` to save appointments, favorites, health metrics, name, and theme on the device.

## Tech Stack

- **Framework:** Flutter (Material 3)
- **Language:** Dart
- **Local Storage:** `shared_preferences`
- **State Management:** `ValueNotifier` and `ValueListenableBuilder`
- **Design:** Figma high-fidelity prototype
- **Tools:** Visual Studio Code, Git and GitHub

## Screenshots

| Login | Home | Explore |
|---|---|---|
| ![Login]<img width="627" height="876" alt="Login" src="https://github.com/user-attachments/assets/eebc9b03-cf19-4a58-8f7f-88695dd0d4ec" />
) | ![Home](screenshots/home.png) | ![Explore](screenshots/explore.png) |

| Calendar | Chat | Profile |
|---|---|---|
| ![Calendar](screenshots/calendar.png) | ![Chat](screenshots/chat.png) | ![Profile](screenshots/profile.png) |

## Design

Figma prototype: [MedEase Figma Design](https://www.figma.com/design/your-file-link)

## How to Run Locally

1. Ensure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
2. Clone this repository:
   ```bash
   git clone https://github.com/your-username/medease.git
   cd medease
   ```
3. Install the dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app on a connected device, emulator, or Chrome:
   ```bash
   flutter run
   ```
   To run in Chrome: `flutter run -d chrome`

## Project Structure
      
```
medease/
├── lib/
│   └── main.dart        # App source code (screens, data store, widgets)
├── screenshots/         # App screenshots used in this README
├── pubspec.yaml         # Dependencies
└── README.md
```

## Author

**Lizardo Gerald**
PC16 – Mobile Development with Lab, 
