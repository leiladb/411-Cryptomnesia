import Foundation
import Observation // Needed for @Observable below.

// The four media types; CaseIterable lets the pickers loop over them automatically.
// Codable lets it be saved to a file (stored as its raw text, e.g. "Movie").
enum MediaType: String, CaseIterable, Codable {
    case movie = "Movie"
    case book = "Book"
    case music = "Music"
    case show = "Show"

    // Icon for each type, kept here so every screen can reuse it.
    var symbolName: String {
        switch self {
        case .movie: return "film"
        case .book: return "book"
        case .music: return "music.note"
        case .show: return "tv"
        }
    }
}

// One logged piece of media.
// Codable so the list can be turned into JSON and saved to disk.
struct MediaItem: Codable, Identifiable {
    var id = UUID()
    var title: String
    var type: MediaType
    var rating: Int          // 1...5
    var notes: String
    var date: Date           // A real date so we can check the year (was a String).
    var isShared: Bool
}

// A friend and the last thing they logged.
struct Friend {
    var name: String
    var recentActivity: String
}

// Shared data store; @Observable makes screens redraw automatically when it changes.
// A class (not a struct) so every screen shares the same copy instead of its own.
@Observable
class MediaStore {
    // didSet runs after every add/edit, so changes are saved right away
    // without the screens having to remember to call save().
    var items: [MediaItem] {
        didSet { save() }
    }
    var friends: [Friend] = SampleData.friends

    // File in the app's Documents folder where the list is kept between launches.
    private let saveURL = URL.documentsDirectory.appending(path: "media.json")

    init() {
        // Load what was saved last time; on first launch (no file yet) use the sample data.
        if let data = try? Data(contentsOf: saveURL),
           let saved = try? JSONDecoder().decode([MediaItem].self, from: data) {
            items = saved
        } else {
            items = SampleData.items
        }
    }

    // Helper: writes the whole list to disk as JSON.
    private func save() {
        do {
            let data = try JSONEncoder().encode(items)
            // .atomic writes to a temp file first so a crash mid-save can't corrupt the old file.
            try data.write(to: saveURL, options: .atomic)
        } catch {
            print("Could not save media items: \(error)")
        }
    }
}

// Starting data shown on first launch, before anything has been saved.
enum SampleData {
    // Helper: makes a Date from year, month, day so the sample data stays easy to read.
    static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? .now
    }
    static let items: [MediaItem] = [
        MediaItem(title: "Dune: Part Two", type: .movie, rating: 5,
                  notes: "Incredible visuals and sound design.", date: day(2026, 10, 12), isShared: true),
        MediaItem(title: "Project Hail Mary", type: .book, rating: 5,
                  notes: "Couldn't put it down.",date: day(2026, 10, 3), isShared: true),
        MediaItem(title: "Currents - Tame Impala", type: .music, rating: 4,
                  notes: "Great for late night drives.", date: day(2026, 9, 28), isShared: false),
        MediaItem(title: "Arcane", type: .show, rating: 5,
                  notes: "Animation is unreal.",date: day(2026, 9, 15), isShared: true),
        MediaItem(title: "Everything Everywhere All at Once", type: .movie, rating: 4,
                  notes: "Chaotic in the best way.",date: day(2026, 8, 30), isShared: false)
    ]

    static let friends: [Friend] = [
        Friend(name: "Alex", recentActivity: "Finished Severance, Season 2"),
        Friend(name: "Jordan", recentActivity: "Listened to Blonde"),
        Friend(name: "Sam", recentActivity: "Read Piranesi"),
        Friend(name: "Taylor", recentActivity: "Watched Past Lives")
    ]
}
//code assisted by claude.ai
