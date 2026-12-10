import SwiftUI

// One screen for both adding and editing since the form is identical either way.
struct AddEditView: View {

    // Shared data so we can read and save items.
    @Environment(MediaStore.self) private var store

    // Closes this screen after saving, replaces popViewController.
    @Environment(\.dismiss) private var dismiss

    // nil = adding a new entry, an id = editing the entry with that id.
    var editingID: UUID? = nil

    // Where the edited entry currently sits in the store (looked up by id, so it's always right).
    private var editingIndex: Int? {
        guard let editingID else { return nil }
        return store.items.firstIndex { $0.id == editingID }
    }

    // Form values; @State makes the screen redraw when they change.
    @State private var title = ""
    @State private var type: MediaType = .movie
    @State private var rating = 3.0 // Double because Slider needs one, converted to Int on save.
    @State private var notes = ""
    @State private var isShared = false
    @State private var date = Date() // Defaults to today; can be changed with the date picker.

    // Shows the "Missing title" popup when true.
    @State private var showMissingTitle = false

    var body: some View {
        // Form gives a standard iOS layout without manual spacing/constraints.
        Form {
            Section("Title") {
                TextField("e.g. Dune, Currents, Piranesi", text: $title)
            }

            Section("Type") {
                Picker("Type", selection: $type) {
                    ForEach(MediaType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Rating") {
                HStack(spacing: 12) {
                    // step: 1 snaps to whole numbers, no manual rounding needed.
                    Slider(value: $rating, in: 1...5, step: 1)
                    // Fixed width so the slider doesn't shift as the number changes.
                    Text("\(Int(rating)) / 5")
                        .frame(width: 50)
                }
            }

            Section("Notes") {
                // Multi-line text box, like UITextView.
                TextEditor(text: $notes)
                    .frame(height: 120)
            }

            Section {
                // Lets you log something you finished on an earlier day.
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Toggle("Share with friends", isOn: $isShared)
            }

            Section {
                Button("Save", action: save)
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(editingID == nil ? "Add Entry" : "Edit Entry")
        // Fill in the form when the screen opens (only matters when editing).
        .onAppear(perform: loadExistingItem)
        // Popup shown if you try to save without a title.
        .alert("Missing title", isPresented: $showMissingTitle) {
            Button("OK") {}
        } message: {
            Text("Please enter a title.")
        }
    }

    // Helper: fills the form with the item being edited; kept separate to keep body clean.
    private func loadExistingItem() {
        // Adding a new entry, so leave the form blank.
        guard let index = editingIndex else { return }

        let item = store.items[index]
        title = item.title
        type = item.type
        rating = Double(item.rating)
        notes = item.notes
        isShared = item.isShared
        date = item.date
    }

    // Helper: validates and saves; kept separate so all save logic is in one spot.
    private func save() {
        // Trim spaces so a blank-looking title doesn't count.
        let name = title.trimmingCharacters(in: .whitespaces)

        // Block saving without a title.
        guard !name.isEmpty else {
            showMissingTitle = true
            return
        }

        // Keep the same id when editing so it stays the same entry; new entries get a fresh one.
        let item = MediaItem(id: editingID ?? UUID(),
                             title: name,
                             type: type,
                             rating: Int(rating),
                             notes: notes,
                             date: date,
                             isShared: isShared)

        if let index = editingIndex {
            // Editing: replace the item in place.
            store.items[index] = item
        } else {
            // Adding: insert at the top so newest shows first.
            store.items.insert(item, at: 0)
        }

        // Go back; Home refreshes on its own since it watches the same store.
        dismiss()
    }
}
//code assisted by claude.ai
