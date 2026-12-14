# Cryptomnesia

*CPSC 411 – iOS Mobile Application Development: Final Project*
**By Leila De Belen and Justin Cox**

> **Cryptomnesia** (n.): when a forgotten memory comes back and you don't recognize it as a memory.

Cryptomnesia is an iOS app for logging the media you consume: movies, books, music, and shows. It's easy to forget what you thought of a movie, or whether you already read a book years ago. With Cryptomnesia you log each thing when you finish it, with a rating, notes, and the date, and build up an archive of everything you've been into. You can also track a yearly goal and share entries with friends.

**Target users:** anyone who consumes media, mainly younger users who move between shows, albums, and books. It's a mobile app because logging should take seconds, right when you finish something, without opening a laptop or a website.

---

## Features

- **Log media**: add a movie, book, album, or show with a title, type, 1–5 star rating, notes, date, and a "share with friends" option.
- **Edit and delete**: tap an entry to edit it, or swipe left to delete it.
- **Filter**: show All, or only Movies, Books, Music, or Shows.
- **Saved on the device**: entries and profile settings stay after the app is closed.
- **Profile stats**: total entries, average rating, friend count, and a yearly goal (12 per year) with a progress bar that only counts this year's entries.
- **Editable profile**: tap your name or handle to change it, and turn a public profile on or off.
- **Friends**: see friends and their recent activity, and invite new friends by name.
- **Input checks**: an entry can't be saved without a title.

---

## Screenshots

| Home | Add Entry | Edit Entry |
|:---:|:---:|:---:|
| ![Home](screenshots/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-12-13%20at%2022.23.24.png) | ![Add Entry](screenshots/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-12-13%20at%2022.04.51.png) | ![Edit Entry](screenshots/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-12-13%20at%2022.04.45.png) |

| Profile | Friends | Invite a Friend |
|:---:|:---:|:---:|
| ![Profile](screenshots/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-12-13%20at%2022.23.30.png) | ![Friends](screenshots/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-12-13%20at%2022.04.58.png) | ![Invite](screenshots/Simulator%20Screenshot%20-%20iPhone%2017%20Pro%20-%202026-12-13%20at%2022.05.12.png) |

*Screenshots taken in the iOS Simulator (iPhone 17 Pro).*

---

## Screens & Navigation

The app uses a `NavigationStack` with **Home** as the root screen. Every other screen is pushed from Home.

```
                         ┌──────────────────┐
                         │       Home       │
                         │  (list + filter) │
                         └────────┬─────────┘
                                  │
     ┌──────────────┬─────────────┼───────────────┬──────────────┐
     │ Profile      │ Friends     │ "+" button    │ tap an entry │
     ▼              ▼             ▼               ▼              │
┌──────────┐  ┌───────────┐  ┌───────────┐  ┌───────────┐        │
│ Profile  │  │  Friends  │  │ Add Entry │  │ Edit Entry│◄───────┘
│ (stats,  │  │ (list,    │  └───────────┘  └───────────┘
│  goal)   │  │  invite)  │       └── same AddEditView ──┘
└──────────┘  └───────────┘
```

| Screen | What it does |
|---|---|
| **Home** | Shows all logged entries with type icon, stars, date, a notes preview, and a shared icon. Filter by type, swipe to delete, tap to edit, "+" to add. |
| **Add / Edit** | One form for both. Title, type, rating slider, notes, date picker, and share toggle. Edit mode fills in the existing entry. |
| **Profile** | Editable name and handle, stats (logged, average rating, friends), yearly goal progress, public profile toggle. |
| **Friends** | Friend list with recent activity, and an **Invite** button to add a friend by name. |

---

## How to Build & Run

**Requirements:** a Mac with **Xcode 26** or later. The app runs on **iOS 26.5** or later.

1. Clone the repository:
   ```bash
   git clone https://github.com/leiladb/411-Cryptomnesia.git
   ```
2. Open `Cryptomnesia/Cryptomnesia.xcodeproj` in Xcode.
3. Pick an iPhone simulator (for example, iPhone 17) from the device menu.
4. Press **⌘R** to build and run.

No packages, API keys, or accounts are needed. On first launch the app shows sample entries and friends so it isn't empty.

> **Tip:** to reset the app to its sample data, delete the app from the simulator and run it again.

---

## Code Structure

All source files are in `Cryptomnesia/Cryptomnesia/`:

| File | Contents |
|---|---|
| `AppDelegate.swift` | The `@main` SwiftUI `App` struct (`CryptomnesiaApp`). It creates the shared `MediaStore` and the `NavigationStack`. The file kept its Milestone 1 name. |
| `Models.swift` | `MediaType` enum, `MediaItem` and `Friend` structs, the `MediaStore` class (all app data and saving/loading), and `SampleData`. |
| `HomeView.swift` | Home screen and `MediaRow`, the view for one list row. |
| `AddEditView.swift` | The add/edit form and its save and validation logic. |
| `ProfileView.swift` | Profile screen and `StatView`, the reusable stat box. |
| `FriendsView.swift` | Friends screen and the invite popup. |

### Key design decisions

- **SwiftUI with one shared data store.** `MediaStore` is an `@Observable` class, created once in the App struct and passed to every screen with `.environment(...)`. When the data changes, every screen that shows it redraws automatically.
- **Saving to a JSON file.** `MediaItem` is `Codable`. The `items` array has a `didSet` that writes it to `Documents/media.json` whenever it changes (add, edit, or delete), and the store loads it again on launch. We chose a JSON file over Core Data or SwiftData because the data is a simple list and this keeps it easy to understand.
- **Small settings use `@AppStorage`.** The profile name, handle, and public profile toggle are saved in UserDefaults.
- **Entries have a unique ID (`UUID`).** Edits and deletes find entries by ID, not by position in the list, so the right entry changes even when the list is filtered.
- **Dates are real `Date` values.** That lets the yearly goal count only this year's entries, and dates are shown in the user's local format.
- **One screen for adding and editing.** `AddEditView(editingID:)` is in add mode when the ID is `nil` and in edit mode when it has one, so the form logic exists only once.

---

## Development History

| Milestone | Focus |
|---|---|
| **Milestone 1** | UIKit interface: view controllers, Auto Layout, `UIStackView`, `UITableView`, navigation |
| **Milestone 2** | All screens rebuilt in SwiftUI |
| **Final** | Working logic: saving to disk, edit and delete, dates and date picker, yearly goal, profile editing, friend invites |

---

## Known Limitations & Future Work

- **Friends are only in memory.** Invited friends aren't saved after the app closes, and there are no real accounts, so sharing doesn't reach other devices. A future version would add accounts and a backend.
- **No search or sort.** Searching by title and sorting by date or rating would be the next features.
- **No profile photos.** The profile uses an SF Symbol placeholder.
- **More stats.** For example, charts by media type with Swift Charts.

---

## Credits

Built by **Leila De Belen** and **Justin Cox** for CPSC 411. Parts of the code were written with assistance from [Claude](https://claude.ai) and are marked in the source files.
