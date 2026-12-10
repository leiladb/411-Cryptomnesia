import SwiftUI

// List of friends and their recent activity.
struct FriendsView: View {

    // Shared data where the friends list lives.
    @Environment(MediaStore.self) private var store

    // Shows the "Invite a friend" popup when true.
    @State private var showInvite = false

    // Name typed into the invite popup.
    @State private var newFriendName = ""

    var body: some View {
        // List replaces all the UITableView setup; names are unique so they work as IDs.
        List(store.friends, id: \.name) { friend in
            Label {
                VStack(alignment: .leading) {
                    Text(friend.name)
                    Text(friend.recentActivity)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                // Generic icon since there are no real profile photos yet.
                Image(systemName: "person.circle.fill")
            }
        }
        .navigationTitle("Friends")
        .toolbar {
            Button("Invite") {
                newFriendName = ""   // Start with an empty box each time.
                showInvite = true
            }
        }
        // Popup with a text box to add a friend by name.
        .alert("Invite a friend", isPresented: $showInvite) {
            TextField("Friend's name", text: $newFriendName)
            Button("Cancel", role: .cancel) {}
            Button("Add", action: addFriend)
        } message: {
            Text("Enter your friend's name.")
        }
    }

    // Helper: adds the typed name to the friends list.
    private func addFriend() {
        let name = newFriendName.trimmingCharacters(in: .whitespaces)
        // Skip blank names, and names already in the list (names are used as row IDs).
        guard !name.isEmpty, !store.friends.contains(where: { $0.name == name }) else { return }
        store.friends.append(Friend(name: name, recentActivity: "Just joined"))
    }
}
//code assisted by claude.ai
