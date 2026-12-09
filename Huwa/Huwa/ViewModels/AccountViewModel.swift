
import Foundation
import Observation
import FirebaseFirestore

@Observable
class AccountViewModel {
    var errorMessage: String?
    // numbers on the profile
    var experienceCount = 0
    var badgeCount = 0
    var followerCount = 0
    @ObservationIgnored var isPreview = false

    func requestRole(_ role: UserRole, displayName: String, details: String, user: AppUser) async throws {
        guard !isPreview else { return }
        let request = RoleApplication(userId: user.id, userName: user.firstName + " " + user.lastName, requestedRole: role, displayName: displayName, details: details, status: .pending, adminNote: nil)
        try Firestore.firestore().collection("roleApplications").document(request.id).setData(from: request)
        await NotificationService.notifyAdmins(title: "New role request", message: request.userName + " wants to be a " + role.rawValue)
    }

    func loadStats(userId: String) async {
        guard !isPreview else { return }
        let db = Firestore.firestore()
        do {
            experienceCount = try await db.collection("experiences").whereField("userId", isEqualTo: userId).count.getAggregation(source: .server).count.intValue
            badgeCount = try await db.collection("earnedBadges").whereField("userId", isEqualTo: userId).count.getAggregation(source: .server).count.intValue
            followerCount = try await db.collection("users").whereField("followingIds", arrayContains: userId).count.getAggregation(source: .server).count.intValue
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    static var preview: AccountViewModel {
        let viewModel = AccountViewModel()
        viewModel.isPreview = true
        viewModel.experienceCount = 12
        viewModel.badgeCount = 8
        viewModel.followerCount = 124
        return viewModel
    }
}
