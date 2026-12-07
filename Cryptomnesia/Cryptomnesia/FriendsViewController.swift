import SwiftUI

// List of friends and their recent activity.
struct FriendsView: View {

    // Shared data where the friends list lives.
    @Environment(MediaStore.self) private var store

    // Shows the "Invite a friend" popup when true.
    @State private var showInvite = false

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
            Button("Invite") { showInvite = true }
        }
        // Placeholder popup since inviting isn't built yet.
        .alert("Invite a friend", isPresented: $showInvite) {
            Button("OK") {}
        } message: {
            Text("Invites will be added in a later milestone.")
        }
    }
}
//code assisted by claude.ai
