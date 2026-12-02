//
//  SampleData.swift
//  Huwa
//
//  Sample data. Previews use it, and the upload button on the login screen
//  writes it to Firestore once. Each person keeps their own samples in a
//  "SampleData+<feature>.swift" file with its own upload button.
//

import Foundation
import FirebaseFirestore

enum SampleData {
    static let day: TimeInterval = 86_400

    static let abbas = AppUser(id: "sample-abbas", firstName: "Abbas", lastName: "Alasfoor", email: "abbas@gmail.com", role: .explorer, interests: ["Arts & Crafts", "Outdoors"], homeArea: "Adliya", bio: "Weekend potter and sunrise hiker.", photoURL: nil, points: 1240, isProfilePublic: true, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 10, businessName: nil)
    static let jamal = AppUser(id: "sample-jamal", firstName: "Jamal", lastName: "Almahhari", email: "jamal@gmail.com", role: .explorer, interests: ["Water Sports"], homeArea: "Muharraq", bio: "Kayak every Friday.", photoURL: nil, points: 2310, isProfilePublic: true, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 15, businessName: nil)
    static let ahmed = AppUser(id: "sample-ahmed", firstName: "Ahmed", lastName: "Sarhan", email: "ahmed@host.huwa.bh", role: .host, interests: ["Outdoors"], homeArea: "Manama", bio: "", photoURL: nil, points: 0, isProfilePublic: true, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 10, businessName: "Green Beaches Bahrain")
    static let abdulaziz = AppUser(id: "sample-abdulaziz", firstName: "Abdulaziz", lastName: "Alhussaini", email: "abdulaziz@provider.huwa.bh", role: .provider, interests: ["Arts & Crafts"], homeArea: "Adliya", bio: "", photoURL: nil, points: 0, isProfilePublic: true, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 10, businessName: "Clay Studio Bahrain")
    static let mohammed = AppUser(id: "sample-mohammed", firstName: "Mohammed", lastName: "Sadiq", email: "mohammed@admin.huwa.bh", role: .admin, interests: [], homeArea: "Manama", bio: "", photoURL: nil, points: 0, isProfilePublic: false, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 10, businessName: nil)
    static let users = [abbas, jamal, ahmed, abdulaziz, mohammed]

    static let pottery = Activity(id: "sample-pottery", title: "Beginner Pottery Workshop", summary: "Learn to shape your first bowl on the wheel.", category: "Arts & Crafts", symbol: "paintpalette", difficulty: .beginner, providerId: abdulaziz.id, providerName: "Clay Studio Bahrain", price: 15, durationMinutes: 120, capacity: 8, minimumAge: 12, area: "Adliya", address: "Block 338, Road 3803", latitude: 26.2125, longitude: 50.5925, imageURL: nil, included: ["Clay", "Tools", "Apron"], rating: 5, reviewCount: 1, status: .approved, adminNote: nil)
    static let kayak = Activity(id: "sample-kayak", title: "Sunset Kayaking", summary: "Paddle along the coast at golden hour.", category: "Water Sports", symbol: "water.waves", difficulty: .intermediate, providerId: abdulaziz.id, providerName: "Clay Studio Bahrain", price: 20, durationMinutes: 90, capacity: 10, minimumAge: 14, area: "Amwaj", address: "Amwaj Marina", latitude: 26.2870, longitude: 50.6580, imageURL: nil, included: ["Kayak", "Life jacket"], rating: 4, reviewCount: 1, status: .approved, adminNote: nil)
    static let cooking = Activity(id: "sample-cooking", title: "Bahraini Cooking Class", summary: "Cook machboos with a local chef.", category: "Food & Cooking", symbol: "fork.knife", difficulty: .beginner, providerId: abdulaziz.id, providerName: "Clay Studio Bahrain", price: 18, durationMinutes: 150, capacity: 12, minimumAge: 10, area: "Muharraq", address: "Old Souq", latitude: 26.2570, longitude: 50.6110, imageURL: nil, included: ["Ingredients", "Recipe card"], rating: 0, reviewCount: 0, status: .approved, adminNote: nil)
    static let photo = Activity(id: "sample-photo", title: "Fort Photography Walk", summary: "Capture Bahrain Fort at sunrise.", category: "Photography", symbol: "camera", difficulty: .beginner, providerId: abdulaziz.id, providerName: "Clay Studio Bahrain", price: 0, durationMinutes: 90, capacity: 15, minimumAge: 0, area: "Seef", address: "Qal'at al-Bahrain", latitude: 26.2335, longitude: 50.5205, imageURL: nil, included: ["Guide"], rating: 0, reviewCount: 0, status: .approved, adminNote: nil)
    static let yoga = Activity(id: "sample-yoga", title: "Beach Yoga", summary: "Morning yoga by the sea.", category: "Wellness", symbol: "leaf", difficulty: .beginner, providerId: abdulaziz.id, providerName: "Clay Studio Bahrain", price: 8, durationMinutes: 60, capacity: 20, minimumAge: 16, area: "Zallaq", address: "Zallaq Beach", latitude: 26.0450, longitude: 50.4870, imageURL: nil, included: ["Mat"], rating: 0, reviewCount: 0, status: .approved, adminNote: nil)
    static let oud = Activity(id: "sample-oud", title: "Oud for Beginners", summary: "Your first lesson on the oud.", category: "Music", symbol: "music.note", difficulty: .beginner, providerId: abdulaziz.id, providerName: "Clay Studio Bahrain", price: 12, durationMinutes: 60, capacity: 6, minimumAge: 10, area: "Manama", address: "Road 1702", latitude: 26.2235, longitude: 50.5822, imageURL: nil, included: ["Oud to use"], rating: 0, reviewCount: 0, status: .pending, adminNote: nil)
    static let activities = [pottery, kayak, cooking, photo, yoga, oud]

    static let potterySoon = ActivitySession(id: "sample-potterySoon", activityId: pottery.id, date: Date().addingTimeInterval(2 * day), capacity: 8, bookedCount: 5)
    static let potteryFull = ActivitySession(id: "sample-potteryFull", activityId: pottery.id, date: Date().addingTimeInterval(4 * day), capacity: 8, bookedCount: 8)
    static let potteryPast = ActivitySession(id: "sample-potteryPast", activityId: pottery.id, date: Date().addingTimeInterval(-10 * day), capacity: 8, bookedCount: 7)
    static let kayakPast = ActivitySession(id: "sample-kayakPast", activityId: kayak.id, date: Date().addingTimeInterval(-7 * day), capacity: 10, bookedCount: 6)
    static let kayakSoon = ActivitySession(id: "sample-kayakSoon", activityId: kayak.id, date: Date().addingTimeInterval(3 * day), capacity: 10, bookedCount: 2)
    static let cookingSoon = ActivitySession(id: "sample-cookingSoon", activityId: cooking.id, date: Date().addingTimeInterval(5 * day), capacity: 12, bookedCount: 4)
    static let photoSoon = ActivitySession(id: "sample-photoSoon", activityId: photo.id, date: Date().addingTimeInterval(6 * day), capacity: 15, bookedCount: 3)
    static let yogaSoon = ActivitySession(id: "sample-yogaSoon", activityId: yoga.id, date: Date().addingTimeInterval(1 * day), capacity: 20, bookedCount: 9)
    static let sessions = [potterySoon, potteryFull, potteryPast, kayakPast, kayakSoon, cookingSoon, photoSoon, yogaSoon]

    /// Writes users, activities and sessions to Firestore.
    static func upload() throws {
        let db = Firestore.firestore()
        for item in users { try db.collection("users").document(item.id).setData(from: item) }
        for item in activities { try db.collection("activities").document(item.id).setData(from: item) }
        for item in sessions { try db.collection("sessions").document(item.id).setData(from: item) }
    }
}
