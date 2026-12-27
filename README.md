# Jia

> Every day has a story. Save yours.

![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2?logo=dart&logoColor=white)
![Storage](https://img.shields.io/badge/Storage-On--device-green)

Jia is a Flutter application for writing and organizing personal notes, with all data stored on your device. The long-term goal is a calendar-based digital diary where you can write and revisit entries by date.

> **Project status:** In development. The current build is a notes app and appears as **Folio Notes** in its interface. The calendar-based diary view is planned but not yet implemented.

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Data Storage](#data-storage)
- [Known Limitations](#known-limitations)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Sponsorship](#sponsorship)
- [Author](#author)
- [License](#license)

## Features

| Area | Capabilities |
| --- | --- |
| Notes | Create, edit, and delete notes, with confirmation before deleting or discarding changes |
| Organization | Four categories (Personal, Work, Ideas, Checklist) and pinned notes |
| Search and filter | Search titles, content, and categories; filter by category, pinned, or reminders |
| Reminders | Pick a date and time, or use the "In 1 hour" and "Tomorrow 9 AM" shortcuts |
| Alerts | In-app alert history with an unread count |
| Appearance | Light, dark, and system themes |
| Responsive layout | Bottom navigation on narrow screens, side navigation rail on wide screens |
| Bug reporting | Record issues with device details and an optional screenshot, saved locally |

## Tech Stack

| Technology | Purpose |
| --- | --- |
| [Flutter](https://flutter.dev) | Application framework |
| [Dart](https://dart.dev) | Programming language |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Local data storage |
| [image_picker](https://pub.dev/packages/image_picker) | Screenshot selection for bug reports |

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47.0 or later (includes Dart 3.14 or later)
- Git
- An IDE such as Android Studio or VS Code
- A target device, emulator, or browser, with the matching platform toolchain

### Installation

```bash
git clone https://github.com/AkshayKPrajapati/jia.git
cd jia
flutter pub get
```

### Running the App

```bash
flutter doctor              # Check your environment
flutter devices             # List available devices
flutter run -d <device-id>  # Run on a chosen device
```

The repository includes project folders for Android, iOS, web, Windows, macOS, and Linux.

## Usage

1. Tap **New note**.
2. Enter a title, your text, or both.
3. Choose a category, and optionally pin the note or set a reminder.
4. Tap the check icon to save.
5. Use the search bar and filter chips to find the note later.

Theme settings, reminder alerts, and bug reporting are under the **More** tab.

## Project Structure

```text
jia/
├── lib/
│   └── main.dart     # Application code: models, storage, and UI
├── test/             # Widget tests
├── android/          # Platform projects
├── ios/
├── web/
├── windows/
├── macos/
├── linux/
└── pubspec.yaml      # Dependencies and project metadata
```

## Data Storage

Notes, alerts, bug reports, and settings are stored locally using `shared_preferences`.

- No account is required, and the app has no cloud sync or backup feature.
- Stored data is **not encrypted** by the app. Avoid saving passwords or other sensitive information.
- Bug reports stay on the device and are not sent to the developer. To report a problem to the project, [open a GitHub issue](https://github.com/AkshayKPrajapati/jia/issues).

## Known Limitations

- Reminders appear only while the app is open. System notifications are not supported.
- Image selection on iOS requires a photo library usage description in `ios/Runner/Info.plist`, which has not yet been added.
- The bundled widget test is still the Flutter template and does not match the app.

## Roadmap

- [ ] Calendar-based diary view with date-wise entries
- [ ] Mood tracking
- [ ] Image attachments for notes
- [ ] System notifications and daily journaling reminders
- [ ] Secure authentication and encrypted storage
- [ ] Cloud backup and synchronization
- [ ] Export entries
- [ ] Creative surprises and hidden Easter eggs

## Contributing

Contributions are welcome, including bug reports, feature ideas, design improvements, documentation, and code.

1. Fork the repository.
2. Create a branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m "Add your feature"`
4. Push the branch: `git push origin feature/your-feature`
5. Open a pull request.

For major changes, please open an issue first to discuss your proposal.

## Sponsorship

Jia is an independent project. You can support it through financial sponsorship, hosting and infrastructure, UI/UX design, development tools, technology partnerships, or project promotion.

For sponsorship or collaboration enquiries, email [infotechdeveloperswork@gmail.com](mailto:infotechdeveloperswork@gmail.com).

Starring the repository also helps others discover the project.

## Author

**Akshay Kumar Prajapati**, Java Backend Developer

- GitHub: [@AkshayKPrajapati](https://github.com/AkshayKPrajapati)
- Email: [infotechdeveloperswork@gmail.com](mailto:infotechdeveloperswork@gmail.com)

## License

This repository does not currently include a license file.
