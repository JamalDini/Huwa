//
//  AuthViewModel.swift
//  Huwa
//
//  The only place that calls Firebase Authentication (same as the Class 1 lab),
//  plus the signed-in user's Huwa profile from the "users" collection.
//

import Foundation
import Observation
import FirebaseAuth
import FirebaseFirestore

@Observable
class AuthViewModel {
    var user: User?                  // nil = nobody is signed in
    var profile: AppUser?            // Huwa profile: name, role, points…
    var isCheckingSession = true     // true until Firebase reports the session

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var handle: AuthStateDidChangeListenerHandle?
    @ObservationIgnored private var profileListener: ListenerRegistration?

    // Session management: Firebase calls this closure on launch,
    // after sign in and after sign out
    func startListening() {
        guard !isPreview, handle == nil else { return }
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.user = user
            self?.listenToProfile(email: user?.email)
        }
    }

    /// Keeps `profile` up to date (points, role, suspended…). The profile has the same email.
    private func listenToProfile(email: String?) {
        profileListener?.remove()
        profileListener = nil
        profile = nil
        guard let email else {
            isCheckingSession = false
            return
        }
        profileListener = Firestore.firestore().collection("users")
            .whereField("email", isEqualTo: email.lowercased())
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.profile = snapshot?.documents.first.flatMap { try? $0.data(as: AppUser.self) }
                self?.isCheckingSession = false
            }
    }

    func signIn(email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        UserDefaults.standard.set(result.user.uid, forKey: UserDefaultsKeys.userID)
    }

    /// Creates the Firebase account and returns its user ID.
    func signUp(email: String, password: String) async throws -> String {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        UserDefaults.standard.set(result.user.uid, forKey: UserDefaultsKeys.userID)
        return result.user.uid
    }

    func signOut() throws {
        try Auth.auth().signOut()
        UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.userID)
    }

    /// Saves the signed-in user's profile (points, saved activities, following…).
    func saveProfile(_ profile: AppUser) throws {
        self.profile = profile
        guard !isPreview else { return }
        try Firestore.firestore().collection("users").document(profile.id).setData(from: profile)
    }

    /// For #Preview: 0 Sara, 1 Ali, 2 Fatima (host), 3 Khalid (provider), 4 Noor (admin).
    static func preview(_ index: Int = 0) -> AuthViewModel {
        let auth = AuthViewModel()
        auth.isPreview = true
        auth.isCheckingSession = false
        auth.profile = SampleData.users[index]
        return auth
    }
}
