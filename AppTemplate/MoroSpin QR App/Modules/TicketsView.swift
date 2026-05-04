import SwiftUI
import CoreImage.CIFilterBuiltins
import SwiftData

// MARK: - QR Code Generator
struct QRCodeGenerator {
    static func generate(gameType: String, date: Date) -> String {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let dateString = dateFormatter.string(from: date)
        let data = "\(gameType),\(dateString)".data(using: .utf8)
        filter.setValue(data, forKey: "inputMessage")
        if let outputImage = filter.outputImage {
            if let cgimg = context.createCGImage(outputImage, from: outputImage.extent) {
                let uiImage = UIImage(cgImage: cgimg)
                return uiImage.pngData()?.base64EncodedString() ?? ""
            }
        }
        return ""
    }
}

// MARK: - Ticket Model
struct TicketItem: Identifiable {
    let id = UUID()
    let title: String
    let imageName: String   // asset name
    let date: Date
    let time: String
    let venue: String
    let isActive: Bool

    var qrBase64: String {
        QRCodeGenerator.generate(gameType: title, date: date)
    }
}

enum TicketsTab { case tickets, bonuses }

// MARK: - Tickets View
struct TicketsView: View {
    @State private var selectedTab: TicketsTab = .tickets
    @State private var expandedTicket: UUID? = nil

    // Fixed events from the mockup
    let tickets: [TicketItem] = [
        TicketItem(
            title: "VIP Night Party",
            imageName: "event1",
            date: {
                var c = DateComponents(); c.year = 2026; c.month = 6; c.day = 25
                return Calendar.current.date(from: c) ?? Date()
            }(),
            time: "20:00",
            venue: "MoroSpin Casino, LA",
            isActive: true
        ),
        TicketItem(
            title: "Night Wibes",
            imageName: "event2",
            date: {
                var c = DateComponents(); c.year = 2026; c.month = 5; c.day = 20
                return Calendar.current.date(from: c) ?? Date()
            }(),
            time: "22:00",
            venue: "Club Eclipse",
            isActive: false
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Title
            Text("Tickets & Bonuses")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 56)
                .padding(.bottom, 16)

            // Segmented control
            segmentedControl
                .padding(.horizontal, 20)
                .padding(.bottom, 20)

            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    if selectedTab == .tickets {
                        ForEach(tickets) { ticket in
                            TicketCard(
                                ticket: ticket,
                                isExpanded: expandedTicket == ticket.id,
                                onShowCode: {
                                    withAnimation(.spring(response: 0.4)) {
                                        expandedTicket = expandedTicket == ticket.id ? nil : ticket.id
                                    }
                                }
                            )
                        }
                    } else {
                        BonusesView()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                
                Spacer(minLength: 120.fitH)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bg()
    }

    private var segmentedControl: some View {
        HStack(spacing: 0) {
            segmentButton("Tickets", tab: .tickets)
            segmentButton("Bonuses", tab: .bonuses)
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(red: 0.08, green: 0.12, blue: 0.28))
        )
    }

    private func segmentButton(_ label: String, tab: TicketsTab) -> some View {
        Button(action: { withAnimation(.easeInOut(duration: 0.2)) { selectedTab = tab } }) {
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(selectedTab == tab ? .white : .white.opacity(0.5))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    Group {
                        if selectedTab == tab {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(LinearGradient(
                                    colors: [Color(red: 0.25, green: 0.55, blue: 1.00), Color(red: 0.15, green: 0.38, blue: 0.88)],
                                    startPoint: .leading, endPoint: .trailing
                                ))
                        } else {
                            RoundedRectangle(cornerRadius: 10).fill(Color.clear)
                        }
                    }
                )
        }
    }
}

// MARK: - Ticket Card
struct TicketCard: View {
    let ticket: TicketItem
    let isExpanded: Bool
    let onShowCode: () -> Void

    private let df: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "dd.MM.yyyy"; return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            if isExpanded {
                // QR expanded view
                VStack(spacing: 16) {
                    if let img = qrImage {
                        Image(uiImage: img)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 220, height: 220)
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                    }
                    Text("Take a screenshot of the QR code")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.bottom, 8)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                // Normal ticket view
                HStack(alignment: .top, spacing: 12) {
                    // Event image
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 72, height: 88)
                        .overlay(
                            Image(ticket.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 72, height: 88)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        )

                    // Info
                    VStack(alignment: .leading, spacing: 5) {
                        Text(ticket.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)

                        HStack(spacing: 5) {
                            Image(systemName: "calendar")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                            Text(df.string(from: ticket.date))
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        HStack(spacing: 5) {
                            Image(systemName: "clock")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                            Text(ticket.time)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        HStack(spacing: 5) {
                            Image(systemName: "mappin")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                            Text(ticket.venue)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                        }

                        // Status badge
                        Text(ticket.isActive ? "Active" : "Used")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(ticket.isActive ? Color(red: 0.25, green: 0.85, blue: 0.50) : Color(red: 0.95, green: 0.38, blue: 0.38))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule().strokeBorder(
                                    ticket.isActive ? Color(red: 0.25, green: 0.85, blue: 0.50) : Color(red: 0.95, green: 0.38, blue: 0.38),
                                    lineWidth: 1
                                )
                            )
                    }

                    Spacer()

                    // Mini QR
                    if let img = qrImage {
                        Image(uiImage: img)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 58, height: 58)
                            .padding(6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.white))
                    }
                }
                .padding(14)
            }

            // Show code button
            Button(action: onShowCode) {
                Text(isExpanded ? "Hide code" : "Show code")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.20))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(
                                colors: [Color(red: 0.95, green: 0.73, blue: 0.20), Color(red: 0.88, green: 0.55, blue: 0.10)],
                                startPoint: .leading, endPoint: .trailing
                            ))
                    )
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(red: 0.07, green: 0.12, blue: 0.28))
                .overlay(RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(Color(red: 0.20, green: 0.40, blue: 0.80).opacity(0.35), lineWidth: 1))
        )
    }

    private var qrImage: UIImage? {
        guard let data = Data(base64Encoded: ticket.qrBase64),
              let img = UIImage(data: data) else { return nil }
        return img
    }
}

// MARK: - Bonuses View
struct BonusesView: View {
    @Query private var users: [UserModel]
    @Environment(\.modelContext) private var modelContext

    var user: UserModel? { users.first }

    // Bonus expires 2 days after account creation
    var expiryDate: Date {
        (user?.dateCreated ?? Date()).addingTimeInterval(2 * 24 * 3600)
    }

    var isExpired: Bool { Date() >= expiryDate }
    var didActivate: Bool { user?.didActivateBonus ?? false }

    @State private var timeLeft: TimeInterval = 0
    @State private var timer: Timer? = nil

    var days: Int    { Int(timeLeft) / 86400 }
    var hours: Int   { (Int(timeLeft) % 86400) / 3600 }
    var minutes: Int { (Int(timeLeft) % 3600) / 60 }
    var seconds: Int { Int(timeLeft) % 60 }

    var body: some View {
        VStack(spacing: 0) {
            if didActivate {
                // Already activated state
                VStack(spacing: 14) {
                    Text("🎉")
                        .font(.system(size: 52))
                    Text("Bonus Activated!")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Text("50 free spins have been added to your account")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .foregroundColor(Color(red: 0.95, green: 0.73, blue: 0.20))
                        Text("\(user?.freeSpins ?? 0) free spins available")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color(red: 0.95, green: 0.73, blue: 0.20))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .padding(.horizontal, 16)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(red: 0.07, green: 0.12, blue: 0.28))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(Color(red: 0.20, green: 0.40, blue: 0.80).opacity(0.35), lineWidth: 1))
                )

            } else if isExpired {
                // Expired state
                VStack(spacing: 14) {
                    Text("⏰")
                        .font(.system(size: 52))
                    Text("Bonus Expired")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Text("This offer has expired. Stay tuned for new bonuses!")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(red: 0.07, green: 0.12, blue: 0.28))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(Color(red: 0.20, green: 0.40, blue: 0.80).opacity(0.35), lineWidth: 1))
                )

            } else {
                // Active bonus with countdown
                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        Image("bonus")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("50 Free Spins")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            Text("Use before expiration date")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.6))

                            // Countdown
                            HStack(spacing: 6) {
                                countdownUnit(value: days, label: "Days")
                                colon
                                countdownUnit(value: hours, label: "Hours")
                                colon
                                countdownUnit(value: minutes, label: "Minutes")
                                colon
                                countdownUnit(value: seconds, label: "Seconds")
                            }
                            .padding(.top, 4)
                        }

                        Spacer()
                    }
                    .padding(16)

                    // Activate button
                    Button(action: activate) {
                        Text("Activate")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(red: 0.08, green: 0.10, blue: 0.22))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(LinearGradient(
                                        colors: [Color(red: 0.95, green: 0.73, blue: 0.20), Color(red: 0.88, green: 0.55, blue: 0.10)],
                                        startPoint: .leading, endPoint: .trailing
                                    ))
                            )
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(red: 0.07, green: 0.12, blue: 0.28))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(Color(red: 0.20, green: 0.40, blue: 0.80).opacity(0.35), lineWidth: 1))
                )
            }
        }
        .onAppear { startTimer() }
        .onDisappear { stopTimer() }
    }

    // MARK: - Subviews
    private func countdownUnit(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text(String(format: "%02d", value))
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
//                .frame(minWidth: 30)
                .padding(.horizontal, 4)
                .padding(.vertical, 3)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.10)))
            Text(label)
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
        }
    }

    private var colon: some View {
        Text(":")
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.white.opacity(0.6))
            .padding(.bottom, 10)
    }

    // MARK: - Logic
    private func startTimer() {
        updateTimeLeft()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            updateTimeLeft()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateTimeLeft() {
        let remaining = expiryDate.timeIntervalSince(Date())
        timeLeft = max(0, remaining)
    }

    private func activate() {
        guard let user = user else { return }
        user.didActivateBonus = true
        user.freeSpins += 50
        try? modelContext.save()
    }
}
