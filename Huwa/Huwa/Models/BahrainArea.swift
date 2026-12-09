
import Foundation

struct BahrainArea: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var latitude: Double
    var longitude: Double

    static let all = [
        BahrainArea(name: "Manama", latitude: 26.2235, longitude: 50.5876),
        BahrainArea(name: "Adliya", latitude: 26.2120, longitude: 50.5930),
        BahrainArea(name: "Seef", latitude: 26.2350, longitude: 50.5330),
        BahrainArea(name: "Muharraq", latitude: 26.2572, longitude: 50.6119),
        BahrainArea(name: "Amwaj", latitude: 26.2870, longitude: 50.6580),
        BahrainArea(name: "Isa Town", latitude: 26.1736, longitude: 50.5478),
        BahrainArea(name: "Riffa", latitude: 26.1300, longitude: 50.5550),
        BahrainArea(name: "Zallaq", latitude: 26.0450, longitude: 50.4870)
    ]
}
