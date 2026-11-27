import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            if authViewModel.isLoggedIn {
                HomeView()
            } else {
                LoginView()
            }
        }
        .tint(AppColors.yellow)
    }
}
