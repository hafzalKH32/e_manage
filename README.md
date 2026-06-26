# eManage — Resource Management System

<div align="center">

**A beautifully crafted Flutter app for managing people, projects, and resource allocations.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![BLoC](https://img.shields.io/badge/State-BLoC-8B5CF6)
![License](https://img.shields.io/badge/License-Private-gray)

</div>

---

## Overview

**eManage** is a mobile-first resource management system built with Flutter. It lets team leads and managers track employees, manage active projects, and allocate resources — all from a clean, warm-toned interface designed to feel human and intuitive.

### Core Modules

| Module | Description |
|---|---|
| 📊 **Dashboard** | At-a-glance overview of resources, projects, and recent allocations |
| 👥 **Resources** | Employee directory with type filters, search, and individual profiles |
| 📁 **Projects** | Project cards with status, priority, progress, and full detail views |
| 📍 **Allocations** | Resource location tracking with a guided 4-step allocation wizard |
| 🔍 **Search** | Real-time local search across employees and projects |

---

## Screenshots

> _Run the app and explore — the design is best experienced in motion._

---

## Features

### ✨ Splash Screen
- Animated logo scale + fade entrance
- "eManage" title slides up on load
- Smooth fade transition into the main app

### 📊 Dashboard
- Summary cards for resources, projects, and allocations
- **"See all"** buttons navigate directly to the corresponding tab
- Search bar opens a full-screen local search overlay
- Live BLoC-driven data updates

### 👥 Resources (Employee Directory)
- Filter by department: Design, Development, QA, Marketing, DevOps
- Inline search by name or type
- Colour-coded status dots (available / allocated / on leave)
- Tap any row for a full detail screen

### 📁 Projects
- Cards show name, client, category emoji, status pill, priority badge
- Animated progress bar per project
- Filter by status (Active / Planning / On Hold / Completed)
- Detail screen: team members, budget, timeline, completion ring

### 📍 Allocations
- **4-step wizard** for new allocations:
  1. **Who?** — grid of available team members (tap = auto-advance)
  2. **Which project?** — list of active/planning projects with progress bars (tap = auto-advance)
  3. **Details** — role input, visual allocation % picker (tiles + slider + big circle), date range, remote toggle
  4. **Review** — full summary before submitting
- Animated step progress bar at the top
- Breadcrumb chips show previously selected resource/project as context
- On success: auto-refreshes resource statuses, returns to list

### 🔍 Search
- Auto-focuses keyboard on open
- Searches employees by name, type, skills, location
- Searches projects by name, client, category, status
- **Highlights matching text** in amber
- Fade transition from dashboard

### ⏳ Custom Loader — `EManageLoader`
Replaces all generic spinners with an animated "eManage" text that **fills with dark colour left-to-right**, like ink flowing into the letters, then drains back. Uses `ShaderMask` + animated `LinearGradient`.

---

## Architecture

```
lib/
├── main.dart                     # Entry point → SplashScreen
│
├── blocs/                        # State management (BLoC pattern)
│   ├── resource/                 # ResourceBloc, events, states
│   ├── project/                  # ProjectBloc, events, states
│   └── allocation/               # AllocationBloc, events, states
│
├── core/
│   └── theme/app_theme.dart      # Centralised colour palette & text styles
│
├── data/
│   ├── models/                   # ResourceModel, ProjectModel, AllocationModel
│   └── repositories/
│       └── mock_data_repository.dart   # Seeded mock data (no backend required)
│
├── screens/
│   ├── splash/splash_screen.dart
│   ├── app_shell.dart            # IndexedStack + bottom nav + AppShellController
│   ├── dashboard/dashboard_screen.dart
│   ├── resources/
│   │   ├── resource_list_screen.dart
│   │   └── resource_detail_screen.dart
│   ├── projects/
│   │   ├── project_list_screen.dart
│   │   └── project_detail_screen.dart
│   ├── allocations/
│   │   ├── allocation_screen.dart        # Allocation list + "New" button
│   │   └── new_allocation_wizard.dart    # 4-step wizard
│   └── search/search_screen.dart
│
└── widgets/
    └── emanage_loader.dart       # Custom text-fill loading animation
```

### State Management — BLoC

Each feature module has its own **BLoC** triad:

```
Event  →  Bloc  →  State
```

| BLoC | Key Events | Key States |
|---|---|---|
| `ResourceBloc` | `LoadResources`, `FilterResources`, `RefreshResources` | `ResourceLoaded`, `ResourceLoading` |
| `ProjectBloc` | `LoadProjects`, `FilterProjects`, `RefreshProjects` | `ProjectLoaded`, `ProjectLoading` |
| `AllocationBloc` | `LoadAllocations`, `AllocateResource`, `DeallocateResource` | `AllocationLoaded`, `AllocationOperationSuccess` |

### Navigation

- **Bottom tab navigation** via `AppShell` with `IndexedStack` (preserves scroll/filter state per tab)
- **`AppShellController`** (InheritedWidget) allows child screens to call `AppShellController.of(context)?.switchTab(index)` to jump tabs without lifting state
- **Wizard** opens via `PageRouteBuilder` with a custom slide-up transition

---

## Tech Stack

| Package | Version | Purpose |
|---|---|---|
| `flutter_bloc` | `^9.1.1` | State management |
| `equatable` | `^2.0.5` | Value equality for BLoC states/events |
| `google_fonts` | `^6.2.1` | Outfit typeface throughout the app |
| `fl_chart` | `^0.69.0` | Charts on detail screens |
| `intl` | `^0.20.2` | Date formatting |
| `flutter_launcher_icons` | `^0.14.3` | Custom app icon generation |

---

## Design System

### Colour Palette

| Token | Hex | Usage |
|---|---|---|
| `bgPrimary` | `#FAFAF7` | App background (warm off-white) |
| `bgCard` | `#F2EDE5` | Card surfaces |
| `bgSurface` | `#E8E2D9` | Secondary surfaces, inactive states |
| `bgWhite` | `#FFFFFF` | Modals, dialogs |
| `textPrimary` | `#1C1917` | Headings, primary labels |
| `textSecondary` | `#57534E` | Supporting labels |
| `textMuted` | `#A8A29E` | Captions, placeholders |
| `primary` | `#292524` | Interactive elements, buttons |
| `success` | `#22C55E` | Available status, active counts |
| `danger` | `#EF4444` | Deallocate, error states |
| `warning` | `#F59E0B` | On-site badge, partial allocation |
| `info` | `#3B82F6` | Remote badge, planning status |

### Typography
All text uses the **Outfit** typeface from Google Fonts with weights ranging from `w400` (body) to `w800` (loader branding).

---

## Getting Started

### Prerequisites
- Flutter SDK `≥ 3.x`
- Dart SDK `≥ 3.11.5`
- Xcode (for iOS) or Android Studio (for Android)

### Running the app

```bash
# Clone the repo
git clone <repo-url>
cd e_manage

# Install dependencies
flutter pub get

# Run on a connected device or simulator
flutter run

# Or specify a device
flutter run -d <device-id>
```

### Generating app icons

```bash
dart run flutter_launcher_icons
```

### Running on iOS Simulator

```bash
# List available simulators
flutter devices

# Run on simulator
flutter run -d "iPhone 17 Pro"
```

---

## Custom Loader — `EManageLoader`

The app ships with a custom animated text-fill loader in [`lib/widgets/emanage_loader.dart`](lib/widgets/emanage_loader.dart).

### Usage

```dart
// Full-screen page loader (used for list loading states)
const EManagePageLoader(message: 'Loading projects…')

// Inline text loader (used in dashboard skeleton cards)
const EManageLoader(fontSize: 24)

// Compact "eM" loader for tight spaces
const EManageMiniLoader(fontSize: 18)
```

### How it works

```
ShaderMask (BlendMode.srcIn)
  └── LinearGradient (animates fill boundary left → right)
        ├── Filled zone:   Color(0xFF1C1917)  ← dark ink
        ├── Ink-front:     Color(0xFF7A736B)  ← soft edge
        └── Unfilled zone: Color(0xFFC4BDB5)  ← warm gray
```

The `AnimationController` runs `repeat(reverse: true)` with `Curves.easeInOut`, creating a natural fill-then-drain breathing cycle (~2.6s total).

---

## Project Status

| Feature | Status |
|---|---|
| Dashboard with live BLoC data | ✅ Done |
| Resource list + filters + detail | ✅ Done |
| Project list + filters + detail | ✅ Done |
| Allocation list + deallocation | ✅ Done |
| 4-step allocation wizard | ✅ Done |
| Local search with text highlight | ✅ Done |
| Animated splash screen | ✅ Done |
| Custom app icon | ✅ Done |
| Custom text-fill loader | ✅ Done |
| Backend / API integration | 🔜 Future |
| Authentication | 🔜 Future |
| Push notifications | 🔜 Future |

---

## Folder Naming Conventions

- **BLoC files**: `<feature>_bloc.dart`, `<feature>_event.dart`, `<feature>_state.dart`
- **Screens**: `<feature>_screen.dart` or `<feature>_detail_screen.dart`
- **Models**: `<feature>_model.dart`
- **Private widgets** (within a screen file): prefixed with `_` (e.g., `_AllocationCard`)
- **Shared widgets** (across screens): live in `lib/widgets/`

---

<div align="center">
  Built with Flutter · Designed to feel human
</div>
