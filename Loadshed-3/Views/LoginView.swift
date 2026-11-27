import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            VStack(spacing: 22) {
                VStack(spacing: 12) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 54, weight: .bold))
                        .foregroundColor(AppColors.text)
                        .frame(width: 112, height: 112)
                        .background(AppColors.yellow)
                        .cornerRadius(28)
                    Text("LoadShed")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(AppColors.text)
                    Text("Track every power cut")
                        .font(.title3)
                        .foregroundColor(AppColors.grey)
                }
                .padding(.bottom, 24)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Email").fontWeight(.semibold)
                    TextField("you@example.com", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(15)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Password").fontWeight(.semibold)
                    SecureField("Password", text: $password)
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(15)
                }

                if !authViewModel.errorMessage.isEmpty {
                    Text(authViewModel.errorMessage)
                        .foregroundColor(AppColors.red)
                        .font(.footnote)
                }

                Button {
                    if isCreatingAccount {
                        authViewModel.signUp(email: email, password: password)
                    } else {
                        authViewModel.login(email: email, password: password)
                    }
                } label: {
                    Text(isCreatingAccount ? "Sign up" : "Login")
                        .font(.headline.bold())
                        .foregroundColor(AppColors.text)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(AppColors.yellow)
                        .cornerRadius(15)
                }

                Button {
                    isCreatingAccount.toggle()
                    authViewModel.errorMessage = ""
                } label: {
                    Text(isCreatingAccount ? "Already have an account? Login" : "No account? Sign up")
                        .foregroundColor(AppColors.grey)
                }
            }
            .padding(28)
        }
    }
}
