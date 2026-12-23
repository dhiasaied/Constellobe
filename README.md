<div align="center">

# Constellobe

**Jewelry for every place on your ear.**

A Flutter app for composing a constellation of earrings: pick a place on the ear, pick a piece, see it worn, and box the whole stack in one tap.

![Flutter](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-0E3A30)
![Version](https://img.shields.io/badge/version-1.0.0-D23A1E)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Project Objectives](#project-objectives)
- [Features](#features)
- [Technologies Used](#technologies-used)
- [UI/UX Design](#uiux-design)
- [Project Architecture](#project-architecture)
- [Installation](#installation)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Screenshots & Preview](#screenshots--preview)
- [Video Presentation](#video-presentation)
- [Performance & Optimization](#performance--optimization)
- [Responsive Design](#responsive-design)
- [Security](#security)
- [Future Improvements](#future-improvements)
- [Author](#author)
- [License](#license)

---

## Overview

Constellobe is a mobile storefront built around a single interaction: composing an ear stack. The home screen shows an illustrated portrait with four places to wear a piece (helix, upper lobe, second lobe and first lobe). Choosing a piece puts it on the ear, the total updates, and one button moves the complete stack into a gift box.

The name joins *constellation*, the word for a curated group of ear piercings, and *lobe*.

Around the builder there is a full shopping flow: a filterable range, pieces that can be turned around in 3D, saved looks, checkout and order tracking. A style studio recolors the whole application live.

The app runs entirely on the device. It has no backend, no account and no online payment: orders are stored locally and marked as paid on delivery.

## Project Objectives

- Let people judge a combination of earrings on an ear before buying it.
- Keep the path from first tap to full box as short as possible.
- Give every screen the same header, navigation, components and voice.
- Give users real control over the colors of the app without ever letting it become unreadable.
- Keep business rules separate from the interface so that both are easy to test and change.

## Features

| Area | What it does |
| --- | --- |
| **Ear** | Four places, 13 designs, a running total, undo, clear, a surprise stack, and tap-to-select on the portrait |
| **Worn preview** | Pieces settle into place; hoops and drops sway when added or touched; a complete ear is joined up as a constellation |
| **Your portrait** | Three hairstyles, seven hair colors and six skin tones, or one of three ready sitters |
| **Three finishes** | Polished silver, gold vermeil (+$12) and smoked silver (+$6), chosen per piece |
| **Pieces** | The full range, filtered by kind and by place, with a page for each design |
| **3D turntable** | Every piece can be dragged through a full turn, in every finish |
| **Looks** | Four studio stacks, plus your own saved stacks with undo on delete |
| **Box** | A 3D gift box that fills up, quantity controls, free-shipping progress and an arrival window |
| **Checkout** | Validated delivery form, gift note, standard or express shipping, payment on delivery |
| **Orders** | Order history with progress estimated from the order date |
| **Style** | Eight palettes and a mixer for page, backdrop, ink and accent, with a hex field |
| **Persistence** | Stack, portrait, box, looks, orders and colors are restored on the next launch |

## Technologies Used

| Technology | Role |
| --- | --- |
| [Flutter](https://flutter.dev) 3.27 / Dart 3.6 | Application framework and language |
| [provider](https://pub.dev/packages/provider) | State management with `ChangeNotifier` |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Local storage of small JSON documents |
| `CustomPainter` | Portraits, icons, the brand mark and the constellations, all drawn as vectors |
| flutter_test / flutter_lints | Unit, widget and layout tests; static analysis |
| Yeseva One and Albert Sans | Bundled typefaces, under the SIL Open Font License |
| Three.js and Playwright | Development only: render the jewelry and the gift box in `tool/jewelry` |

## UI/UX Design

- **Cut paper and metal.** Portraits are built from flat sheets of solid color; the jewelry is the only thing with shine. The interface contains no gradients, and a test keeps it that way.
- **One shape.** Cards, buttons, fields and tabs share the *lobe*: three round corners and one tight one.
- **One motif.** Four-pointed stars joined by a line appear in the mark, on the ear, on the splash screen and in order progress.
- **One navigation.** Five tabs stay in place on every screen, including inner pages. The header always holds the mark or a way back, the title, and a way to your orders.
- **One icon set.** Seventeen icons drawn for the app on a 24-unit grid with a single stroke weight.
- **Typography.** Yeseva One carries names, headings and prices; Albert Sans carries everything else.
- **Accessible by design.** Controls carry screen-reader labels, the turntable and the color strips can be stepped, system text scaling is honored up to 1.4×, and animations are reduced when the device asks for it.
- **Safe customization.** Users choose four colors; every other shade is derived and adjusted when a mix would be hard to read.

## Project Architecture

Constellobe uses a layered, feature-first structure.

```text
features/   Screens, and the shell that holds the navigation
    │
widgets/    Shared interface parts: frame, ear stage, turntable, gift box
    │
art/        Vector artwork: portraits, icons, brand mark
    │
state/      ChangeNotifier controllers: stack, bag, looks, orders, theme
    │
domain/     Immutable models, the catalogue, pricing and shipping rules
    │
data/       AppStore: JSON documents in local storage
```

- **Domain** models hold no interface code and know how to serialize themselves. Entries that are damaged or no longer in the catalogue are skipped when loading.
- **Controllers** own all changes and persist them. Clock and randomness can be injected for tests.
- **Shell.** `ShellController` owns the current tab and a nested navigator, so inner pages open above the tabs while the navigation bar stays put.
- **Theme** colors are computed by `Palette.from(ThemeChoice)` and exposed as a `ThemeExtension`, so widgets read `context.palette`.

## Installation

**Requirements**

- Flutter 3.27 or a compatible newer version (Dart 3.6.1+)
- Android Studio with an Android SDK, or Xcode on macOS for iOS
- Chrome, to run the web version

From the project folder:

```bash
flutter pub get
```

## Getting Started

Run the app on a connected device, an emulator or Chrome:

```bash
flutter run
flutter run -d chrome
```

Check the code and run the tests:

```bash
flutter analyze
flutter test
```

Create release builds:

```bash
flutter build apk --release
flutter build web --release
flutter build ios --release   # on macOS
```

> The Android release build is currently signed with the debug key. Add your own signing configuration in `android/app/build.gradle` before publishing.

## Project Structure

```text
silverly/                  Project folder
├── assets/
│   ├── box/               Gift box parts, tinted at run time
│   ├── fonts/             Yeseva One, Albert Sans and their licenses
│   └── pieces/            Jewelry renders: <piece>_<view>_<finish>.webp
├── docs/screenshots/      Images used in this README
├── lib/
│   ├── art/               Portraits, icons, brand mark
│   ├── core/              Palette engine and theme
│   ├── data/              Local storage
│   ├── domain/            Models, catalogue and rules
│   ├── features/          splash, shell, stack, pieces, looks, box, checkout, orders, style
│   ├── state/             Controllers
│   ├── widgets/           Shared widgets
│   ├── app.dart           Providers and MaterialApp
│   └── main.dart          Entry point
├── test/                  Domain, palette, flow and layout tests
├── tool/
│   ├── jewelry/           3D studio that renders the pieces and the box
│   └── screens_test.dart  Renders the screens and the app icon to PNG
├── android/ ios/ web/     Platform projects
└── pubspec.yaml
```

## Configuration

No environment variables or API keys are needed. The main settings live in code:

| What | Where |
| --- | --- |
| Pieces, prices and the places they fit | `lib/domain/catalog.dart` |
| Finishes and surcharges | `lib/domain/piece.dart` |
| Shipping fees, delivery times and the free-shipping threshold | `lib/domain/delivery.dart` |
| Hairstyles, skin tones and hole positions | `lib/domain/portrait.dart` |
| Color palettes | `lib/core/palette.dart` |
| Studio looks | `lib/domain/look.dart` |

To render the jewelry again, pass a `node_modules` folder that contains `three` and `playwright-core`. Google Chrome must be installed; the launch flags target Windows.

```bash
node tool/jewelry/render.mjs path/to/node_modules
```

## Screenshots & Preview

| Ear | 3D turntable | Box |
| :---: | :---: | :---: |
| <img src="docs/screenshots/ear.png" width="240" alt="Four silver pieces on an illustrated ear"> | <img src="docs/screenshots/piece.png" width="240" alt="A rope hoop that can be turned"> | <img src="docs/screenshots/box.png" width="240" alt="A gift box holding four pairs"> |

| Pieces | Looks | Style |
| :---: | :---: | :---: |
| <img src="docs/screenshots/pieces.png" width="240" alt="Product grid with filters"> | <img src="docs/screenshots/looks.png" width="240" alt="Studio looks"> | <img src="docs/screenshots/style.png" width="240" alt="Palettes and color mixer"> |

| Your portrait | Order placed | Orders |
| :---: | :---: | :---: |
| <img src="docs/screenshots/portrait.png" width="240" alt="Choosing hair and skin tone"> | <img src="docs/screenshots/confirmation.png" width="240" alt="The closed gift box after ordering"> | <img src="docs/screenshots/orders.png" width="240" alt="Order progress as a constellation"> |

| Lagoon palette | Citron palette | Nightjar palette |
| :---: | :---: | :---: |
| <img src="docs/screenshots/ear-lagoon.png" width="240" alt="The Ear screen in the Lagoon palette"> | <img src="docs/screenshots/ear-citron.png" width="240" alt="The Ear screen in the Citron palette"> | <img src="docs/screenshots/ear-nightjar.png" width="240" alt="The Ear screen in the dark Nightjar palette"> |

<div align="center">
<img src="docs/screenshots/wide-ear.png" width="720" alt="Two-column layout with a navigation rail on a wide screen">
</div>

The screenshots are produced by the project itself. To refresh them, run the command below and copy the images you need from `build/screens`:

```bash
flutter test tool/screens_test.dart
```

## Video Presentation

No presentation video is included in this repository yet.

## Performance & Optimization

- Portraits, icons and the brand mark are vectors, parsed once and cached.
- A 3D turn is a single WebP sheet of 24 views, so turning a piece costs no more than showing an image.
- Jewelry and box images take less than 7 MB in total.
- Thumbnails are decoded at reduced size to save memory.
- Worn pieces sit behind repaint boundaries, so a swaying hoop does not redraw its image.
- Tabs are built on first visit and then kept, with their animations paused while hidden.
- Color drags update the interface live but are written to storage only when the finger lifts.

## Responsive Design

| Width | Layout |
| --- | --- |
| Under 720 px | Navigation bar at the bottom, one main column, total and main button pinned in reach |
| 720 px and above | Navigation rail on the side; the Ear screen, piece pages and the box use two columns when the content has room |

Layout tests open every screen, with and without saved data, at five sizes from 320 × 568 to 1440 × 900, at normal and enlarged text. Tap targets on the five tabs are checked against the 44 px guideline.

## Security

- The app makes no network requests of its own and collects no analytics. By default, web builds load Flutter's rendering engine from Google's CDN.
- It never asks for card or bank details.
- Delivery details are stored only on the device, unencrypted, in the app's private storage. Uninstalling the app removes them, unless the operating system keeps a backup.
- Stored data is validated when it is loaded; unreadable entries are ignored.
- No secrets or API keys are present in the code.

## Future Improvements

- Connect a backend for products, stock and real order tracking
- Add an online payment provider
- Try pieces on the user's own photo
- Add more places on the ear, such as the conch and the tragus
- Translate the interface into more languages

## Author

Dhia Eddine Saied - Full Stack Developer and UI/UX Designer

* GitHub: [@dhiasaied](https://github.com/dhiasaied)
* LinkedIn: [saied-dhia](https://www.linkedin.com/in/saied-dhia)
* TikTok: [@devdhia](https://www.tiktok.com/@devdhia)

## License

© Dhia Eddine Saied — All Rights Reserved.
