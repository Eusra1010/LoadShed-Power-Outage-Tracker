import Foundation

struct Outage: Identifiable {
    let id: String
    var area: String
    var startTime: Date
    var endTime: Date?
    var durationMinutes: Int
    var isActive: Bool
}
