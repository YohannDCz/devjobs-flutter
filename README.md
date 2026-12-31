# Devjobs (Flutter)

A responsive job board built with Flutter, from the
[Devjobs web app challenge](https://www.frontendmentor.io/challenges/devjobs-web-app-HuvC_LP4l) on Frontend Mentor.

![Preview](./preview.jpg)

## Features

- Job list with a layout for mobile (≤ 820 px), tablet (≤ 1220 px) and desktop.
- Filter by title or company, by location, and by full-time contracts. On mobile the extra filters open in a dialog.
- "Load More" pagination (12 jobs at a time).
- Detail page for each job, with working "Company Site" and "Apply Now" links.
- Light and dark mode: follows the system setting, and the header switch toggles it.

## Design

The job list and a job page on each screen size.

<p align="center">
  <img src="docs/screenshots/responsive.jpg" alt="Devjobs on desktop, tablet and phone" width="100%">
</p>

### Desktop

<p align="center">
  <img src="docs/screenshots/desktop-1.jpg" alt="Devjobs, desktop: Job list" width="32%">
  <img src="docs/screenshots/desktop-2.jpg" alt="Devjobs, desktop: Job page" width="32%">
  <img src="docs/screenshots/desktop-3.jpg" alt="Devjobs, desktop: Job list, scrolled" width="32%">
</p>

### Tablet

<p align="center">
  <img src="docs/screenshots/tablet-1.jpg" alt="Devjobs, tablet: Job list" width="24%">
  <img src="docs/screenshots/tablet-2.jpg" alt="Devjobs, tablet: Job page" width="24%">
  <img src="docs/screenshots/tablet-3.jpg" alt="Devjobs, tablet: Job list, scrolled" width="24%">
</p>

### Mobile

<p align="center">
  <img src="docs/screenshots/mobile-1.jpg" alt="Devjobs, mobile: Job list" width="19%">
  <img src="docs/screenshots/mobile-2.jpg" alt="Devjobs, mobile: Job page" width="19%">
  <img src="docs/screenshots/mobile-3.jpg" alt="Devjobs, mobile: Job list, scrolled" width="19%">
</p>

## Project structure

```
lib/
  main.dart                 entry point
  app.dart                  MaterialApp, light/dark theme switching
  data/job_repository.dart  loads and caches assets/data.json
  models/                   Job, Contract, JobSection, JobFilter
  screens/                  home (list + search) and job detail
  theme/                    colours, breakpoints, ThemeData
  widgets/                  header, search bar, job card, company logo
test/                       unit tests (models, filter, repository) and widget tests
```

## Getting started

Requires Flutter 3.47 or later (the app uses the `material_ui` package, which replaces
`package:flutter/material.dart`).

```sh
flutter pub get
flutter run -d chrome      # or any device
flutter analyze
flutter test
```

## Builds

| Target      | Command                                     | Output                                          |
| :---------- | :------------------------------------------ | :---------------------------------------------- |
| Web         | `flutter build web --release`               | `build/web/`                                    |
| Android     | `flutter build apk --release`               | `build/app/outputs/flutter-apk/app-release.apk` |
| Linux       | `flutter build linux --release`             | `build/linux/x64/release/bundle/devjobs`        |
| iOS / macOS | `flutter build ios` / `flutter build macos` | needs a Mac with Xcode                          |

The Android build needs the Android SDK and JDK 17 or later. The Linux build needs `ninja-build` and `libgtk-3-dev`.

GitHub Actions (`.github/workflows/ci.yml`) checks formatting, runs `flutter analyze` and `flutter test`, then builds
the web, Android and Linux targets on every pull request and on every push to `main`.

## Deployment

The site is deployed on Vercel as static files: `vercel.json` skips install and build and sets `build/web` (committed) as the output directory, with every path rewritten to `index.html`.
After changing the app, rebuild it and commit the result:

```sh
flutter build web --release
rm -rf build/web/canvaskit build/web/flutter.js.map   # CanvasKit is loaded from Google's CDN
git add -f build/web
```

## Changelog

### 1.1.1 (17 December 2026): fix the live site

- The live site returned 404: the old `vercel.json` used the legacy `builds` key with `src: "build/web"`, which matches a folder and not files, so Vercel deployed nothing. `vercel.json` now uses `outputDirectory: "build/web"` instead.
- Checked on the Vercel preview deployment of this branch (home page and a job detail URL return 200).

### 1.1.0 (15 December 2026): cleanup, bug fixes and tests

**Bugs fixed**

- Search: the list was reset on every rebuild, and only the last matching company was kept (searching "Blogr" showed
  1 of its 2 jobs). The title/company, location and "Full Time Only" filters now all work.
- Detail page: requirement and role items were read with fixed indexes `[0]` to `[3]`, so jobs with 3 items (Vector)
  crashed and jobs with more than 4 lost items. All items are now listed.
- The "Apply Now" footer was a `Positioned` outside a `Stack`, which threw a layout error.
- The job list used fixed pixel heights for each screen size. It is now a grid that sizes itself, and job titles can
  wrap onto two lines.
- "Load More" loads the next 12 jobs and hides once everything is shown.
- The light/dark switch did nothing. Dark mode now works and follows the system setting by default.
- "Company Site" and "Apply Now" now open their links.
- Tapping the logo pushed a new copy of the home page. It now goes back to the list.

**Refactor and cleanup**

- `lib/` reorganised into `models/`, `data/`, `theme/`, `screens/` and `widgets/`, with one place for colours and
  breakpoints.
- `data.json` is parsed once and cached instead of being decoded on every rebuild.
- Removed the duplicate `business copy.dart`, unused packages (`indexed`, `skein_color_convert`, `cupertino_icons`),
  the C/C++ `.vscode` settings and two broken Firebase workflows.
- Upgraded to Dart 3 and Flutter 3.50, `flutter_lints` 6 and `material_ui`, and replaced APIs that no longer compile.
- Regenerated the Android project (Gradle Kotlin DSL, AGP 9), because the old one no longer builds with current
  Flutter, and removed its unused Firebase config.
- Regenerated `web/index.html` for the current Flutter loader and used the challenge favicon.

**Tests, builds and CI**

- 35 unit and widget tests: JSON parsing, filters, repository caching, layouts at three screen sizes, search,
  pagination, dark mode and the detail page.
- Web, Android (APK) and Linux release builds all pass.
- New GitHub Actions workflow that runs the format check, analyze, tests and the web, Android and Linux builds.

## Author

Yohann Di Crescenzo, [GitHub @YohannDCz](https://github.com/YohannDCz)
