import SwiftUI
import Foundation
import SwiftData
import Observation

protocol LoadDelegate: AnyObject {
    func setOnboardNeeded()
}

@Observable
@MainActor
class LoadingViewModel: LoadDelegate {
    var showSplash = false
    var isWebViewNeeded: Bool = false
    var isFirstLaunch: Bool = UserDefaults.standard.isFirstLaunch
    
    func handleFirstLaunchEnd(context: ModelContext) {
        UserDefaults.standard.isFirstLaunch = false
        isFirstLaunch = false
    }
    
    func setOnboardNeeded() {
        UserDefaults.standard.isFirstLaunch = true
        self.isFirstLaunch = true
    }
}

struct LoadingScreen: View {
    @Bindable var viewModel = LoadingViewModel()
    @Environment(\.modelContext) var context

    var body: some View {
        ZStack {
            if viewModel.showSplash {

            } else {
                if viewModel.isFirstLaunch {
                    OnboardView {
                        viewModel.handleFirstLaunchEnd(context: context)
                    }
                    .ignoresSafeArea()
                } else {
                    if viewModel.isWebViewNeeded {

                    } else {
                        TabBarView(loadDelegate: viewModel)
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

extension UserDefaults {
    private enum Keys {
        static let hasLaunched = "hasLaunched"
    }
    var isFirstLaunch: Bool {
        get {
            !bool(forKey: Keys.hasLaunched)
        }
        set {
            set(!newValue, forKey: Keys.hasLaunched)
        }
    }
}
