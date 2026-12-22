import SwiftUI

enum AppTab: String {
    case agenda, groups, discover
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var account = AccountStore()
    @State private var meetingNotifications = MeetingNotificationStore.shared
    @SceneStorage("selectedTab") private var selectedTab = AppTab.discover

    @State private var huddlSearch = ""
    @State private var groupSearch = ""
    @State private var discoverRoot = UUID()
    @State private var groupsRoot = UUID()
    @State private var meetingRequest: MeetingNotificationRequest?

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Discover", systemImage: "safari", value: .discover) {
                DiscoveryView(searchText: $huddlSearch, root: discoverRoot, meetingRequest: $meetingRequest) { term in
                    groupSearch = term
                    groupsRoot = UUID()
                    selectedTab = .groups
                }
            }
            Tab("Agenda", systemImage: "calendar", value: .agenda) {
                AgendaView {
                    discoverRoot = UUID()
                    selectedTab = .discover
                }
            }
            Tab("Groups", systemImage: "person.2", value: .groups) {
                GroupsView(search: $groupSearch) { term in
                    huddlSearch = term
                    discoverRoot = UUID()
                    selectedTab = .discover
                }
                .id(groupsRoot)
            }
        }
        .tint(HuddlStyle.accent)
        .environment(account)
        .task { await account.restore() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await account.restore() } }
        }
        .onChange(of: meetingNotifications.request) { _, request in
            guard let request else { return }
            meetingRequest = request
            discoverRoot = UUID()
            selectedTab = .discover
            meetingNotifications.consume(request)
        }
    }
}

#Preview("Light") { ContentView().preferredColorScheme(.light) }
#Preview("Dark") { ContentView().preferredColorScheme(.dark) }
