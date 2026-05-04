import SwiftUI
import SwiftData

@main
struct MoroSpin__QR_AppApp: App {
    var body: some Scene {
        WindowGroup {
            LoadingScreen()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            UserModel.self,
            
        ])
    }
}
