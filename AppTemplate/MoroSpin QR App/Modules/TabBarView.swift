import SwiftUI

enum AppTab: CaseIterable {
    case scanner, tickets, events, profile

    var title: String {
        switch self {
        case .scanner: return "Scanner"
        case .tickets: return "Tickets"
        case .events:  return "Events"
        case .profile: return "Profile"
        }
    }

    var icon: String {
        switch self {
        case .scanner: return "qrcode.viewfinder"
        case .tickets: return "ticket.fill"
        case .events:  return "calendar.badge.clock"
        case .profile: return "person.crop.circle"
        }
    }
}

struct TabBarView: View {
    @State private var selected: AppTab = .tickets
    weak var loadDelegate: LoadDelegate?
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selected {
                case .scanner: ScannerView()
                case .tickets: TicketsView()
                case .events:  EventsView()
                case .profile: ProfileView(delegate: loadDelegate)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            CustomTabBar(selected: $selected)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selected: AppTab

    private let accent   = Color(red: 0.30, green: 0.65, blue: 1.00)
    private let bgBar    = Color(red: 0.08, green: 0.09, blue: 0.14)
    private let activeBg = LinearGradient(
        colors: [Color(red: 0.25, green: 0.50, blue: 0.95), Color(red: 0.15, green: 0.35, blue: 0.80)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                tabItem(tab)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(bgBar)
                .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: -4)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private func tabItem(_ tab: AppTab) -> some View {
        let isSelected = selected == tab

        Button(action: { selected = tab }) {
            VStack(spacing: 5) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(activeBg)
                            .frame(width: 60, height: 46)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: isSelected ? 22 : 20, weight: .medium))
                        .foregroundColor(accent)
                }

                Text(tab.title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(accent)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct Mock: View {
    var body: some View {
        VStack { }
            .bg()
    }
}

#Preview {
    TabBarView()
}
