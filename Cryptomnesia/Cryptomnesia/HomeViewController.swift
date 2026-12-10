import SwiftUI

// Main screen: Profile/Friends buttons, a filter, and the media list.
struct HomeView: View {

    // Shared data passed down from the App file.
    @Environment(MediaStore.self) private var store

    // nil = "All", otherwise a specific type (cleaner than using index 0 as "All").
    @State private var filter: MediaType? = nil

    // Items matching the current filter; each keeps its id so edits and deletes hit the right one.
    private var visible: [MediaItem] {
        store.items.filter { filter == nil || $0.type == filter }
    }

    var body: some View {
        VStack(spacing: 12) {

            // Header: buttons + filter.
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    // NavigationLink pushes a new screen, replaces pushViewController.
                    NavigationLink {
                        ProfileView()
                    } label: {
                        // maxWidth: .infinity makes both buttons equal width.
                        Label("Profile", systemImage: "person.crop.circle")
                            .frame(maxWidth: .infinity)
                    }
                    NavigationLink {
                        FriendsView()
                    } label: {
                        Label("Friends", systemImage: "person.2")
                            .frame(maxWidth: .infinity)
                    }
                }
                // Light tinted style, close to the old .tinted() buttons.
                .buttonStyle(.bordered)

                // Segmented filter bound to `filter`, list updates automatically.
                Picker("Filter", selection: $filter) {
                    Text("All").tag(MediaType?.none)
                    // Tags must be optional to match `filter`'s type.
                    ForEach(MediaType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(MediaType?.some(type))
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)

            // Header sits outside the List so the two buttons don't get treated as one tappable row.
            List {
                // ForEach (not List(visible)) because .onDelete only works on ForEach.
                ForEach(visible) { item in
                    // Tapping a row opens it for editing.
                    NavigationLink {
                        AddEditView(editingID: item.id)
                    } label: {
                        MediaRow(item: item)
                    }
                }
                // Swipe left on a row to delete it.
                .onDelete(perform: delete)
            }
            // Plain style to match the old basic table view.
            .listStyle(.plain)
        }
        .navigationTitle("My Media")
        .toolbar {
            // "+" opens a blank Add screen (no id = adding).
            NavigationLink {
                AddEditView()
            } label: {
                Image(systemName: "plus")
            }
        }
    }

    // Helper: deletes swiped rows. The offsets are positions in the *filtered* list,
    // so look up their ids first, then remove those ids from the full list.
    private func delete(at offsets: IndexSet) {
        let ids = offsets.map { visible[$0].id }
        store.items.removeAll { ids.contains($0.id) }
    }
}

// One list row, split out to keep HomeView's body short and readable.
struct MediaRow: View {
    let item: MediaItem

    var body: some View {
        // Filled stars for the rating, empty for the rest (ex: ★★★★☆).
        let stars = String(repeating: "★", count: item.rating) + String(repeating: "☆", count: 5 - item.rating)

        // Icon on the left, title + details stacked on the right.
        Label {
            VStack(alignment: .leading) {
                 HStack {
                    Text(item.title)
                    // Small icon on entries shared with friends.
                    if item.isShared {
                        Image(systemName: "person.2.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                    Text("\(item.type.rawValue)  \(stars)  \(item.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                // Preview of the notes (one line); tap the row to see them in full.
                if !item.notes.isEmpty {
                    Text(item.notes)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            
        } icon: {
            Image(systemName: item.type.symbolName)
        }
    }
}
//code assisted by claude.ai
