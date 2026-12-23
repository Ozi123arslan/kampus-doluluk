# Campus Occupancy

A Flutter app that shows how crowded the cafés, dining hall and gym on YTU's Davutpaşa Campus are right now. Students who are at a venue report "empty / moderate / full" with one tap; reports are weighted by how recent they are, combined, and shown to everyone live.

**Course:** MTM4681 Introduction to Mobile Programming

**Team:** 22

**Repository:** https://github.com/Ozi123arslan/kampus-doluluk

**Project video:** https://drive.google.com/file/d/1GdEIG-Pf5sRYsoiu8Wu0g46yt0WFv6-v/view?usp=drive_link


**Android APK:** https://drive.google.com/drive/folders/1MCQ8ExYHUmAXdo9YFtGmLFngBGLx2HDu

| Member | Responsibility |
| --- | --- |
| Oğuzhan ARSLAN | App development and integration |
| Sıla BAYIR | Venue card, README, problem and existing apps |
| Rabia ŞAHİN | Mockup, venue photos and coordinates |

## Features

- Live occupancy of 7 venues, sorted from emptiest to fullest
- One-tap reports: empty / moderate / full
- Sign-in with a verified @std.yildiz.edu.tr email
- One report per venue every 15 minutes
- Location check: you must be near the venue to report
- Last known status when offline (Hive)
- Current weather and a warning for outdoor seating
- Closed status outside dining hall hours

## Screenshots

| Venue list | Venue detail | Report | Offline |
| --- | --- | --- | --- |
| ![](docs/app_list.jpg.jpeg) | ![](docs/app_detail.jpg.jpeg) | ![](docs/app_report.jpg.jpeg) | ![](docs/app_offline.jpg.jpeg) |

## How to run

1. Install Flutter and clone this repository.
2. `cd app`
3. `flutter pub get`
4. `flutter run`

Run the tests with: `flutter test`

## Packages

See app/pubspec.yaml for versions.

- firebase_core, firebase_auth, cloud_firestore: sign-in and live data
- flutter_riverpod: state management (MVVM)
- hive_ce, hive_ce_flutter: offline storage
- http: weather data from Open-Meteo
- geolocator: distance check

## Milestone 1

| Section | File |
| --- | --- |
| 1–2. Problem, users and existing apps | [docs/1_2_problem_and_existing_apps.pdf](docs/1_2_problem_and_existing_apps.pdf) |
| 3. Features | [docs/3_features.md](docs/3_features.md) |
| 4. Architecture | [docs/4_architecture.md](docs/4_architecture.md) |
| 5. Plan and risks | [docs/5_plan.md](docs/5_plan.md) |
| Mockup (12 screens) | [Figma](https://www.figma.com/design/IMpJjh3kscYoXShQRoBfCW) · [1 Venue list](docs/mockup_1_venue_list.png) · [2 Venue detail](docs/mockup_2_venue_detail.png) · [3 Report sheet](docs/mockup_3_report_sheet.png) · [4 Profile](docs/mockup_4_profile.png) · [5 Sign in](docs/mockup_5_sign_in.png) · [6 Invalid email](docs/mockup_6_invalid_email.png) · [7 Sign up](docs/mockup_7_sign_up.png) · [8 Email verification](docs/mockup_8_email_verification.png) · [9 Offline](docs/mockup_9_offline.png) · [10 Closed](docs/mockup_10_closed.png) · [11 Too far](docs/mockup_11_too_far.png) · [12 Report sent](docs/mockup_12_report_sent.png) |
| Report (PDF) | [docs/Team22_Milestone1_Report.pdf](docs/Team22_Milestone1_Report.pdf) |

## Tech stack

Flutter · Dart · Firebase (Auth, Firestore) · Hive · Riverpod (MVVM) · Open-Meteo API

## Team contributions

| Member | Contribution |
| --- | --- |
| Oğuzhan ARSLAN | Team coordination, architecture, Firebase setup, app development and integration, device testing |
| Sıla BAYIR | Problem and existing apps research, venue card and status chip, README and screenshots |
| Rabia ŞAHİN | Figma mockup and screen map, venue photos, venue coordinates |

## Use of AI

We used Claude for discussing the idea, planning the architecture, drafting the report, writing most of the code and preparing task guides. We ran and tested the app ourselves, and every member can explain the part they are responsible for.
