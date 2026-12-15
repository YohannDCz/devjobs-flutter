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

Requires Flutter 3.47 or later (it uses the `material_ui` package, which replaces `package:flutter/material.dart`).

```sh
flutter pub get
flutter run -d chrome      # or any device
flutter analyze
flutter test
```

## Deployment

The site is deployed on Vercel as static files: `vercel.json` serves the committed `build/web` folder.
After changing the app, rebuild it and commit the result:

```sh
flutter build web --release
rm -rf build/web/canvaskit build/web/flutter.js.map   # CanvasKit is loaded from Google's CDN
git add -f build/web
```

## Author

Yohann Di Crescenzo, [GitHub @YohannDCz](https://github.com/YohannDCz)
