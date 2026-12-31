//
//  AuthViewModel.swift
//

import Foundation
import Observation
import FirebaseAuth
import FirebaseFirestore

@Observable
class AuthViewModel {
    var user: User?                  // nil = nobody is signed in
    var profile: AppUser?            // Huwa profile: name, role, points etc.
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

    // Keeps `profile` up to date (points, role, suspended…). The profile has the same email.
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

    // Creates the Firebase account and returns its user ID.
    func signUp(email: String, password: String) async throws -> String {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        UserDefaults.standard.set(result.user.uid, forKey: UserDefaultsKeys.userID)
        return result.user.uid
    }

    func signOut() throws {
        try Auth.auth().signOut()
        UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.userID)
        // The next person on this phone starts in the normal (Explorer) view
        UserDefaults.standard.removeObject(forKey: RoleTabView.modeKey)
    }

    // Saves the signed-in user's profile (points, saved activities, following…).
    func saveProfile(_ profile: AppUser) throws {
        self.profile = profile
        guard !isPreview else { return }
        try Firestore.firestore().collection("users").document(profile.id).setData(from: profile)
    }

    static func preview(_ index: Int = 0) -> AuthViewModel {
        let auth = AuthViewModel()
        auth.isPreview = true
        auth.isCheckingSession = false
        // A simple pretend user for Xcode previews: 0-1 explorer, 2 host, 3 provider, 4 admin
        let roles: [UserRole] = [.explorer, .explorer, .host, .provider, .admin]
        auth.profile = AppUser(id: "preview-user", firstName: "Preview", lastName: "User", email: "preview@huwa.bh", role: roles[min(index, roles.count - 1)], interests: [], homeArea: "Manama", bio: "", photoURL: nil, points: 0, isProfilePublic: true, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 10, businessName: nil)
        return auth
    }
}
