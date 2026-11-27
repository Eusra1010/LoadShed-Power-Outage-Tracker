
import SwiftUI
import Foundation
import Combine
import FirebaseAuth
import FirebaseAnalytics

@MainActor
final class AuthViewModel: ObservableObject {

    @Published var isLoggedIn: Bool
    @Published var errorMessage = ""

    init() {
        isLoggedIn = Auth.auth().currentUser != nil
    }

    // MARK: - Sign Up

    func signUp(email: String, password: String) {
        errorMessage = ""

        let cleanEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanEmail.isEmpty else {
            errorMessage = "Please enter your email address."
            return
        }

        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return
        }

        Auth.auth().createUser(
            withEmail: cleanEmail,
            password: password
        ) { [weak self] result, error in

            if let error = error {
                self?.errorMessage = Self.friendlyError(error)
                return
            }

            self?.isLoggedIn = result?.user != nil

            Analytics.logEvent(
                AnalyticsEventSignUp,
                parameters: [
                    AnalyticsParameterMethod: "password"
                ]
            )
        }
    }

    // MARK: - Login

    func login(email: String, password: String) {
        errorMessage = ""

        let cleanEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanEmail.isEmpty else {
            errorMessage = "Please enter your email address."
            return
        }

        guard !password.isEmpty else {
            errorMessage = "Please enter your password."
            return
        }

        Auth.auth().signIn(
            withEmail: cleanEmail,
            password: password
        ) { [weak self] result, error in

            if let error = error {
                self?.errorMessage = Self.friendlyError(error)
                return
            }

            self?.isLoggedIn = result?.user != nil

            Analytics.logEvent(
                AnalyticsEventLogin,
                parameters: [
                    AnalyticsParameterMethod: "password"
                ]
            )
        }
    }

    // MARK: - Logout

    func logout() {
        do {
            try Auth.auth().signOut()

            isLoggedIn = false
            errorMessage = ""

        } catch {
            errorMessage = Self.friendlyError(error)
        }
    }

    // MARK: - Firebase Error Messages

    private static func friendlyError(_ error: Error) -> String {

        let nsError = error as NSError

        // Technical details for debugging in Xcode
        print("Firebase Auth error code:", nsError.code)
        print("Firebase Auth error domain:", nsError.domain)
        print("Firebase Auth error details:", nsError.userInfo)

        guard nsError.domain == AuthErrorDomain else {
            return "Something went wrong. Please try again."
        }

        let errorCode = AuthErrorCode.Code(
            rawValue: nsError.code
        )

        switch errorCode {

        case .invalidEmail:
            return "Please enter a valid email address."

        case .invalidCredential,
             .wrongPassword,
             .userNotFound:
            return "Incorrect email or password. Please try again."

        case .emailAlreadyInUse:
            return "This email is already registered. Please log in."

        case .weakPassword:
            return "Please choose a stronger password."

        case .networkError:
            return "Network error. Please check your internet connection."

        case .tooManyRequests:
            return "Too many attempts. Please try again later."

        case .userDisabled:
            return "This account has been disabled."

        case .operationNotAllowed:
            return "Email/password login is not enabled in Firebase."

        case .internalError:
            return "Authentication service error. Please try again later."

        default:
            return "Authentication failed. Please try again."
        }
    }
}
