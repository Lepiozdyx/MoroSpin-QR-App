import SwiftUI
import SwiftData

struct OnboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [UserModel]

    @State private var username: String = ""
    @State private var password: String = ""
    @State private var showError = false
    @State private var isLoggingIn = false

    var onLogin: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Logo
            Image(.moroLogo)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 280)
                .padding(.top, 60)
                .padding(.bottom, 40)

            Spacer()

            // Login card
            VStack(spacing: 16) {
                // Username
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.45, green: 0.65, blue: 1.00))
                    TextField("Username", text: $username)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 15)
                .background(
                    Capsule()
                        .fill(Color(red: 0.08, green: 0.12, blue: 0.28))
                        .overlay(Capsule().strokeBorder(Color(red: 0.25, green: 0.45, blue: 0.85).opacity(0.5), lineWidth: 1))
                )

                // Password
                HStack(spacing: 12) {
                    Image(systemName: "lock.circle")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.45, green: 0.65, blue: 1.00))
                    SecureField("Password", text: $password)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 15)
                .background(
                    Capsule()
                        .fill(Color(red: 0.08, green: 0.12, blue: 0.28))
                        .overlay(Capsule().strokeBorder(Color(red: 0.25, green: 0.45, blue: 0.85).opacity(0.5), lineWidth: 1))
                )

                if showError {
                    Text("Invalid username or password")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 1.0, green: 0.35, blue: 0.35))
                }

                // Login button
                Button(action: login) {
                    Text("Login")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(LinearGradient(
                                    colors: [Color(red: 0.25, green: 0.55, blue: 1.00), Color(red: 0.15, green: 0.40, blue: 0.90)],
                                    startPoint: .leading, endPoint: .trailing
                                ))
                                .shadow(color: Color(red: 0.20, green: 0.50, blue: 1.00).opacity(0.5), radius: 12, x: 0, y: 4)
                        )
                }
                .scaleEffect(isLoggingIn ? 0.97 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: isLoggingIn)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.07, green: 0.10, blue: 0.22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(Color(red: 0.20, green: 0.40, blue: 0.85).opacity(0.35), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 24)

            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bg()
    }

    private func login() {
        showError = false
        isLoggingIn = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            isLoggingIn = false

            guard username == "user" && password == "userPassword" else {
                showError = true
                return
            }

            // Delete all existing UserModels
            users.forEach { modelContext.delete($0) }

            // Create default UserModel
            let newUser = UserModel(
                didActivateBonus: false,
                freeSpins: 3,
                activatedBonuses: 0,
                eventScannet: 0,
                points: 0,
                name: "user"
            )
            modelContext.insert(newUser)
            try? modelContext.save()

            onLogin()
        }
    }
}
