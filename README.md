# MedEase — Healthcare Appointment & Wellness App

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

## Screenshots

<table>
  <tr>
    <td align="center"><b>Login</b></td>
    <td align="center"><b>Home</b></td>
    <td align="center"><b>Explore</b></td>
  </tr>
  <tr>
    <td><img width="200" alt="Login" src="https://github.com/user-attachments/assets/63528ea2-b374-4135-ba70-b538e9ca5edd" /></td>
    <td><img width="200" alt="Home" src="https://github.com/user-attachments/assets/0ab094ac-f355-4626-b97a-9b2697438dba" /></td>
    <td><img width="200" alt="Explore" src="https://github.com/user-attachments/assets/4ad3a01c-37a0-41f2-ac62-63921f1160ce" /></td>
  </tr>
  <tr>
    <td align="center"><b>Calendar</b></td>
    <td align="center"><b>Chat</b></td>
    <td align="center"><b>Profile</b></td>
  </tr>
  <tr>
    <td><img width="200" alt="Calendar" src="<img width="612" height="760" alt="Calendar" src="https://github.com/user-attachments/assets/742be1eb-c954-4baf-8461-f1dc760293f2" />
" /></td>
    <td><img width="200" alt="Chat" src="<img width="625" height="761" alt="Chat" src="https://github.com/user-attachments/assets/3728c3fc-8b44-4f54-b31a-a780047a32a4" />
" /></td>
    <td><img width="200" alt="Profile" src="<img width="635" height="760" alt="profile" src="https://github.com/user-attachments/assets/05fad4aa-4266-43a8-9ccb-862ae0ae073b" />
" /></td>
  </tr>
</table>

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

**Lastname, Firstname**
PC16 – Mobile Development with Lab, Section [Section]
