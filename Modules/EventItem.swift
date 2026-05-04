import SwiftUI
import CoreImage.CIFilterBuiltins

// MARK: - Event Model
struct EventItem: Identifiable {
    let id = UUID()
    let title: String
    let imageName: String
    let date: Date
    let time: String
    let venue: String
    let loyaltyLevel: String
    let description: String

    var qrBase64: String {
        QRCodeGenerator.generate(gameType: title, date: date)
    }
}

// MARK: - Events View
struct EventsView: View {
    @State private var expandedEvent: UUID? = nil
    @State private var showQR: UUID? = nil

    let events: [EventItem] = [
        EventItem(
            title: "Summer Jackpot Tournament",
            imageName: "event1-1",
            date: {
                var c = DateComponents(); c.year = 2026; c.month = 5; c.day = 20
                return Calendar.current.date(from: c) ?? Date()
            }(),
            time: "18:00",
            venue: "MoroSpin Casino",
            loyaltyLevel: "Silver Spinner and above",
            description: "A grand tournament with a prize pool of 1,000,000! Try your luck and become a champion Moro Spin!"
        ),
        EventItem(
            title: "Exclusive Blackjack Night",
            imageName: "event2-2",
            date: {
                var c = DateComponents(); c.year = 2026; c.month = 7; c.day = 22
                return Calendar.current.date(from: c) ?? Date()
            }(),
            time: "21:00",
            venue: "MoroSpin Casino",
            loyaltyLevel: "Gold Spinner and above",
            description: "An exclusive blackjack evening with professional dealers. A prize pool of 500,000 awaits the best player of the night!"
        )
    ]

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Text("Events")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 56)
                    .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(events) { event in
                            EventCard(
                                event: event,
                                isExpanded: expandedEvent == event.id,
                                onToggle: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        expandedEvent = expandedEvent == event.id ? nil : event.id
                                    }
                                },
                                onRegister: {
                                    withAnimation(.spring(response: 0.35)) {
                                        showQR = event.id
                                    }
                                }
                            )
                            .frame(width: UIScreen.main.bounds.width * 0.9)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                    
                    Spacer(minLength: 120.fitH)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .bg()

            // QR overlay
            if let qrID = showQR, let event = events.first(where: { $0.id == qrID }) {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation { showQR = nil }
                    }

                VStack(spacing: 16) {
                    if let img = qrUIImage(for: event) {
                        Image(uiImage: img)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 260, height: 260)
                            .padding(20)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                    }
                    Text("Take a screenshot of the QR code")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.75))
                }
                .transition(.scale(scale: 0.9).combined(with: .opacity))
                .padding(.horizontal, 40)
            }
        }
        .animation(.spring(response: 0.35), value: showQR)
    }

    private func qrUIImage(for event: EventItem) -> UIImage? {
        guard let data = Data(base64Encoded: event.qrBase64) else { return nil }
        return UIImage(data: data)
    }
}

// MARK: - Event Card
struct EventCard: View {
    let event: EventItem
    let isExpanded: Bool
    let onToggle: () -> Void
    let onRegister: () -> Void

    private let df: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "dd.MM.yyyy"; return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            if isExpanded {
                expandedContent
            } else {
                collapsedContent
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.07, green: 0.12, blue: 0.28))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color(red: 0.20, green: 0.45, blue: 0.90).opacity(0.4), lineWidth: 1))
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Collapsed
    private var collapsedContent: some View {
        Button(action: onToggle) {
            HStack(spacing: 0) {
                Image(event.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 110, height: 88)
                    .clipped()

                VStack(alignment: .leading, spacing: 5) {
                    Text(event.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.5))
                        Text(df.string(from: event.date))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    HStack(spacing: 5) {
                        Image(systemName: "location")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.5))
                        Text(event.venue)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.leading, 14)
                .padding(.vertical, 12)

                Spacer()

                chevronIcon(up: false)
                    .padding(.trailing, 12)
            }
            .frame(minHeight: 88)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Expanded
    private var expandedContent: some View {
        VStack(spacing: 0) {
            // Big image with title + chevron overlay
            ZStack(alignment: .topTrailing) {
                Image(event.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
                    .frame(height: 200)
                    .clipped()
                    .overlay(
                        LinearGradient(
                            colors: [.clear, Color.black.opacity(0.65)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(alignment: .bottomTrailing) {
                        Text(event.title)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.trailing)
                            .padding(.trailing, 56)
                            .padding(.leading, 80)
                            .padding(.bottom, 14)
                    }

                Button(action: onToggle) {
                    chevronIcon(up: true)
                }
                .padding(12)
            }

            // Info section
            VStack(alignment: .leading, spacing: 12) {
                // Date / Time / Venue
                HStack(spacing: 14) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.6))
                        Text(df.string(from: event.date))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.6))
                        Text(event.time)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "location")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.6))
                        Text(event.venue)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.85))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)

                // Loyalty
                HStack(spacing: 8) {
                    Text("Required level of loyalty:")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                    Text(event.loyaltyLevel)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .overlay(
                            Capsule().strokeBorder(Color.white.opacity(0.4), lineWidth: 1)
                        )
                }

                // Description
                Text(event.description)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)

                // Registration button
                Button(action: onRegister) {
                    VStack(spacing: 2) {
                        Text("Registration")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(red: 0.08, green: 0.10, blue: 0.22))
                        Text("Get QR-ticket")
                            .font(.system(size: 11))
                            .foregroundColor(Color(red: 0.08, green: 0.10, blue: 0.22).opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(LinearGradient(
                                colors: [Color(red: 0.95, green: 0.73, blue: 0.20), Color(red: 0.88, green: 0.55, blue: 0.10)],
                                startPoint: .leading, endPoint: .trailing
                            ))
                    )
                }
            }
            .padding(16)
        }
    }

    // MARK: - Chevron icon
    private func chevronIcon(up: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.10, green: 0.18, blue: 0.40))
                .frame(width: 36, height: 36)
                .overlay(RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color(red: 0.25, green: 0.50, blue: 0.90).opacity(0.5), lineWidth: 1))
            Image(systemName: up ? "chevron.up" : "chevron.down")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}
