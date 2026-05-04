import SwiftUI
import SwiftData
import PhotosUI

// MARK: - Loyalty Level
enum LoyaltyLevel: String, CaseIterable {
    case bronze  = "Bronze Spinner"
    case silver  = "Silver Spinner"
    case gold    = "Gold Spinner"
    case diamond = "Diamond Spinner"

    var threshold: Int {
        switch self {
        case .bronze:  return 10_000
        case .silver:  return 20_000
        case .gold:    return 30_000
        case .diamond: return 40_000
        }
    }

    var icon: String {
        switch self {
        case .bronze:  return "👑"
        case .silver:  return "👑"
        case .gold:    return "👑"
        case .diamond: return "💎"
        }
    }

    var color: Color {
        switch self {
        case .bronze:  return Color(red: 0.80, green: 0.50, blue: 0.20)
        case .silver:  return Color(red: 0.75, green: 0.75, blue: 0.80)
        case .gold:    return Color(red: 0.95, green: 0.73, blue: 0.20)
        case .diamond: return Color(red: 0.40, green: 0.80, blue: 1.00)
        }
    }

    static func current(for points: Int) -> LoyaltyLevel {
        if points >= 30_000 { return .diamond }
        if points >= 20_000 { return .gold }
        if points >= 10_000 { return .silver }
        return .bronze
    }

    var next: LoyaltyLevel? {
        switch self {
        case .bronze:  return .silver
        case .silver:  return .gold
        case .gold:    return .diamond
        case .diamond: return nil
        }
    }

    var perks: [(emoji: String, label: String)] {
        switch self {
        case .bronze:
            return [("💰", "Cashback"), ("🎁", "Basic bonuses"), ("🎟️", "Entry access"), ("🎰", "Free spins")]
        case .silver:
            return [("💰", "Increased cashback"), ("🎁", "Personal bonuses"), ("🎟️", "Priority entrance"), ("💎", "Silver events")]
        case .gold:
            return [("💰", "Increased cashback"), ("🎁", "Personal bonuses"), ("🎟️", "Priority entrance"), ("💝", "Exclusive events")]
        case .diamond:
            return [("💰", "Max cashback"), ("🎁", "VIP bonuses"), ("🎟️", "VIP entrance"), ("💝", "All events")]
        }
    }
}

// MARK: - Profile View
struct ProfileView: View {
    weak var delegate: LoadDelegate?

    @Query private var users: [UserModel]
    @Environment(\.modelContext) private var modelContext

    @State private var showEditName = false
    @State private var editedName = ""
    @State private var pickerItem: PhotosPickerItem? = nil

    var user: UserModel? { users.first }

    var points: Int { user?.points ?? 0 }
    var level: LoyaltyLevel { LoyaltyLevel.current(for: points) }

    var progressFraction: Double {
        let prev = level == .bronze ? 0 : (LoyaltyLevel.allCases.firstIndex(of: level).map { LoyaltyLevel.allCases[$0 - 1].threshold } ?? 0)
        let next = level.next?.threshold ?? level.threshold
        guard next > prev else { return 1.0 }
        return Double(points - prev) / Double(next - prev)
    }

    var userID: String {
        let raw = (user?.id.uuidString ?? "0000000000").replacingOccurrences(of: "-", with: "")
        let digits = raw.filter(\.isNumber).prefix(10)
        let s = String(digits).padding(toLength: 10, withPad: "0", startingAt: 0)
        return "\(s.prefix(4)) \(s.dropFirst(4).prefix(4)) \(s.dropFirst(8))"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Title
                Text("Profile and Loyalty")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 56)

                // Avatar + name
                avatarSection

                // Loyalty card
                loyaltyCard

                // Stats
                statsCard

                // Logout
                Button(action: { delegate?.setOnboardNeeded() }) {
                    Text("Log Out")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.95, green: 0.35, blue: 0.35))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(red: 0.95, green: 0.35, blue: 0.35).opacity(0.12))
                                .overlay(RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(Color(red: 0.95, green: 0.35, blue: 0.35).opacity(0.4), lineWidth: 1))
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            
            Spacer(minLength: 120.fitH)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bg()
        .sheet(isPresented: $showEditName) {
            editNameSheet
        }
        .onChange(of: pickerItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    user?.photoData = data
                    try? modelContext.save()
                }
            }
        }
    }

    // MARK: - Avatar Section
    private var avatarSection: some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let data = user?.photoData, let uiImg = UIImage(data: data) {
                        Image(uiImage: uiImg)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.5))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(red: 0.15, green: 0.20, blue: 0.40))
                    }
                }
                .frame(width: 90, height: 90)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color(red: 0.95, green: 0.73, blue: 0.20), lineWidth: 2))

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.10, green: 0.15, blue: 0.35))
                            .frame(width: 30, height: 30)
                            .overlay(Circle().strokeBorder(Color(red: 0.95, green: 0.73, blue: 0.20).opacity(0.6), lineWidth: 1))
                        Image(systemName: "camera.fill")
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                    }
                }
            }

            // Name + ID
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(user?.name ?? "User")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    Button(action: {
                        editedName = user?.name ?? ""
                        showEditName = true
                    }) {
                        Image(systemName: "pencil")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }

                HStack(spacing: 8) {
                    Text("ID: \(userID)")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.6))
                    Button(action: { UIPasteboard.general.string = userID }) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }

            Spacer()
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Loyalty Card
    private var loyaltyCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Current level
            HStack(spacing: 12) {
                Text(level.icon)
                    .font(.system(size: 36))
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.rawValue)
                        .font(.system(size: 22, weight: .black))
                        .foregroundColor(level.color)
                    let nextThreshold = level.next?.threshold ?? level.threshold
                    Text("\(formatNum(points))/\(formatNum(nextThreshold))")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    if let next = level.next {
                        Text("Points to next level (\(next.rawValue.components(separatedBy: " ").first ?? ""))")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.55))
                    }
                }
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.12)).frame(height: 8)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [level.color, level.color.opacity(0.6)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: geo.size.width * CGFloat(min(progressFraction, 1.0)), height: 8)
                        .animation(.easeOut(duration: 0.6), value: progressFraction)
                }
            }
            .frame(height: 8)

            // Level badges
            HStack(spacing: 0) {
                ForEach(LoyaltyLevel.allCases, id: \.self) { lvl in
                    let isCurrent = lvl == level
                    VStack(spacing: 4) {
                        Text(lvl.icon)
                            .font(.system(size: isCurrent ? 28 : 22))
                        Text(lvl.rawValue.components(separatedBy: " ").first ?? "")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(isCurrent ? lvl.color : .white.opacity(0.5))
                        Text(lvl.rawValue.components(separatedBy: " ").dropFirst().joined(separator: " "))
                            .font(.system(size: 9))
                            .foregroundColor(isCurrent ? lvl.color : .white.opacity(0.4))
                        Text(formatNum(lvl.threshold))
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(isCurrent ? lvl.color : .white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isCurrent ? lvl.color.opacity(0.12) : Color.clear)
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(isCurrent ? lvl.color : Color.clear, lineWidth: 1.5))
                    )
                }
            }

            // Perks
            VStack(alignment: .leading, spacing: 10) {
                Text("\(level.rawValue) Perks")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)

                HStack(spacing: 0) {
                    ForEach(level.perks, id: \.label) { perk in
                        VStack(spacing: 6) {
                            Text(perk.emoji)
                                .font(.system(size: 26))
                            Text(perk.label)
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.65))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.07, green: 0.10, blue: 0.25))
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color(red: 0.95, green: 0.73, blue: 0.20).opacity(0.4), lineWidth: 1.5))
        )
        .padding(.horizontal, 20)
    }

    // MARK: - Stats Card
    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your statistics")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)

            HStack(spacing: 0) {
                statItem(emoji: "💝", label: "Total event\nscanned", value: formatNum(user?.eventScannet ?? 0))
                dividerV
                statItem(emoji: "🎁", label: "Activated\nbonuses", value: formatNum(user?.activatedBonuses ?? 0))
                dividerV
                statItem(emoji: "👑", label: "Loyalty points\naccumulated", value: formatNum(user?.points ?? 0))
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.07, green: 0.12, blue: 0.28))
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color(red: 0.20, green: 0.40, blue: 0.80).opacity(0.3), lineWidth: 1))
        )
        .padding(.horizontal, 20)
    }

    private func statItem(emoji: String, label: String, value: String) -> some View {
        VStack(spacing: 6) {
            Text(emoji).font(.system(size: 22))
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
    }

    private var dividerV: some View {
        Rectangle()
            .fill(Color.white.opacity(0.12))
            .frame(width: 1, height: 60)
    }

    // MARK: - Edit Name Sheet
    private var editNameSheet: some View {
        VStack(spacing: 20) {
            Text("Edit Name")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 28)

            TextField("Your name", text: $editedName)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(red: 0.08, green: 0.13, blue: 0.30))
                )
                .padding(.horizontal, 24)

            Button(action: {
                guard !editedName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                user?.name = editedName
                try? modelContext.save()
                showEditName = false
            }) {
                Text("Save")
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
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity)
        .background(Color(red: 0.06, green: 0.09, blue: 0.22).ignoresSafeArea())
        .presentationDetents([.height(220)])
    }

    // MARK: - Helpers
    private func formatNum(_ n: Int) -> String {
        let f = NumberFormatter()
        f.groupingSeparator = " "
        f.numberStyle = .decimal
        return f.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}
