import SwiftUI
import FirebaseCore

@main
struct Loadshed_3App: App {
    @StateObject private var authViewModel: AuthViewModel
    @StateObject private var outageViewModel: OutageViewModel

    init() {
        FirebaseApp.configure()
        _authViewModel = StateObject(wrappedValue: AuthViewModel())
        _outageViewModel = StateObject(wrappedValue: OutageViewModel())
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(outageViewModel)
        }
    }
}
