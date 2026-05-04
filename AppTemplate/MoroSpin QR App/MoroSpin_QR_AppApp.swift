import SwiftUI
import SwiftData

struct MoroSpin__QR_AppApp: View {
    var body: some View {
        LoadingScreen()
            .preferredColorScheme(.dark)
            .modelContainer(for: [
                UserModel.self,
            ])
    }
}
