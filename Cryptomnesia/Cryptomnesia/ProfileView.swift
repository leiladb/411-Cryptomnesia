import SwiftUI

// Profile screen: avatar, name, stats, and yearly goal.
struct ProfileView: View {

    // Shared data so stats match what's been logged.
    @Environment(MediaStore.self) private var store
    
    // @AppStorage saves these settings automatically, so they stay after the app closes.
    @AppStorage("profileName") private var name = "Your Name"
    @AppStorage("profileHandle") private var handle = "@yourhandle"
    @AppStorage("isPublicProfile") private var isPublic = true
    
    // Goal of 12 entries a year (about one a month).
    private let yearlyGoal = 12
    
    // Only entries dated this year count toward the yearly goal.
    private var loggedThisYear: Int {
        store.items.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .year) }.count
    }

    // Helper: average rating as text; kept separate so the empty check doesn't clutter the layout.
    private var averageRating: String {
        // Avoid dividing by zero when there are no entries.
        guard !store.items.isEmpty else { return "-" }
        let avg = Double(store.items.map { $0.rating }.reduce(0, +)) / Double(store.items.count)
        return String(format: "%.1f", avg)
    }

    var body: some View {
        VStack(spacing: 16) {

            // Placeholder profile picture using an SF Symbol.
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(height: 100)
                .foregroundStyle(.indigo)

            // Name and handle grouped with tighter spacing so they read as one block.
            VStack(spacing: 4) {
                               // TextFields instead of Text so you can tap to edit them.
                TextField("Your name", text: $name)
                    .font(.title2)
                    .multilineTextAlignment(.center)
                TextField("@handle", text: $handle)
                    .multilineTextAlignment(.center)
            }

            // Three stats side by side using the StatView helper below.
            HStack {
                StatView(value: "\(store.items.count)", caption: "Logged")
                StatView(value: averageRating, caption: "Avg Rating")
                StatView(value: "\(store.friends.count)", caption: "Friends")
            }

            VStack(alignment: .leading) {
                // min() caps it at the goal so it never says "15 of 12".
                Text("Yearly goal: \(min(loggedThisYear, yearlyGoal)) of \(yearlyGoal) logged")
                // ProgressView needs 0 to 1; min() stops it overflowing past full.
                ProgressView(value: min(Double(loggedThisYear) / Double(yearlyGoal), 1))
            }

            Toggle("Public profile", isOn: $isPublic)

            // Pushes everything to the top of the screen.
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .navigationTitle("Profile")
    }
}

// Helper view for one stat, reused three times instead of copy-pasting (replaces makeStat()).
struct StatView: View {
    let value: String
    let caption: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title)
            Text(caption)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        // Equal width so all three stats line up evenly.
        .frame(maxWidth: .infinity)
    }
}
//code assisted by claude.ai
