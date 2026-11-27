import SwiftUI
import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore
import FirebaseAnalytics

@MainActor
final class OutageViewModel: ObservableObject {
    @Published var outages: [Outage] = []
    @Published var areas: [Area] = []
    @Published var activeOutage: Outage?
    @Published var errorMessage = ""

    private let database = Firestore.firestore()

    private var outageCollection: CollectionReference? {
        guard let userID = Auth.auth().currentUser?.uid else { return nil }
        return database.collection("users").document(userID).collection("outages")
    }

    func loadAreas() {
        guard let fileURL = Bundle.main.url(forResource: "areas", withExtension: "json") else {
            errorMessage = "Could not find areas.json in the app bundle."
            return
        }

        do {
            let data = try Data(contentsOf: fileURL)
            areas = try JSONDecoder().decode([Area].self, from: data)
        } catch {
            errorMessage = "Could not read areas.json: \(error.localizedDescription)"
        }
    }

    func loadOutages() {
        guard let collection = outageCollection else {
            outages = []
            activeOutage = nil
            return
        }

        collection.order(by: "startTime", descending: true).getDocuments { [weak self] snapshot, error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }

            let loaded = snapshot?.documents.compactMap { document -> Outage? in
                let data = document.data()
                guard let startTimestamp = data["startTime"] as? Timestamp else { return nil }
                let endTimestamp = data["endTime"] as? Timestamp
                return Outage(
                    id: document.documentID,
                    area: data["area"] as? String ?? "Unknown",
                    startTime: startTimestamp.dateValue(),
                    endTime: endTimestamp?.dateValue(),
                    durationMinutes: data["durationMinutes"] as? Int ?? 0,
                    isActive: data["isActive"] as? Bool ?? false
                )
            } ?? []

            self?.outages = loaded
            self?.activeOutage = loaded.first(where: { $0.isActive })
            self?.errorMessage = ""
        }
    }

    // Save the start time immediately. The timer is calculated from this Firestore date.
    func powerGone(area: String) {
        guard activeOutage == nil else { return }
        guard let collection = outageCollection else {
            errorMessage = "Please log in before recording an outage."
            return
        }

        let start = Date()
        let document = collection.document()
        let data: [String: Any] = [
            "area": area,
            "startTime": Timestamp(date: start),
            "endTime": NSNull(),
            "durationMinutes": 0,
            "isActive": true
        ]

        document.setData(data) { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }

            let outage = Outage(id: document.documentID, area: area, startTime: start, endTime: nil, durationMinutes: 0, isActive: true)
            self?.activeOutage = outage
            self?.outages.insert(outage, at: 0)
            self?.errorMessage = ""
            Analytics.logEvent("power_gone", parameters: ["area": area])
        }
    }

    func powerBack() {
        guard let active = activeOutage, let collection = outageCollection else { return }
        let end = Date()
        let minutes = max(0, Int(end.timeIntervalSince(active.startTime) / 60))

        collection.document(active.id).updateData([
            "endTime": Timestamp(date: end),
            "durationMinutes": minutes,
            "isActive": false
        ]) { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }

            let completed = Outage(id: active.id, area: active.area, startTime: active.startTime, endTime: end, durationMinutes: minutes, isActive: false)
            self?.replaceOutage(completed)
            self?.activeOutage = nil
            self?.errorMessage = ""
            Analytics.logEvent("power_back", parameters: ["area": active.area, "duration_minutes": minutes])
        }
    }

    func updateOutage(outage: Outage) {
        guard let collection = outageCollection else { return }
        let minutes: Int
        let endValue: Any
        if let end = outage.endTime {
            minutes = max(0, Int(end.timeIntervalSince(outage.startTime) / 60))
            endValue = Timestamp(date: end)
        } else {
            minutes = 0
            endValue = NSNull()
        }

        collection.document(outage.id).updateData([
            "area": outage.area,
            "startTime": Timestamp(date: outage.startTime),
            "endTime": endValue,
            "durationMinutes": minutes,
            "isActive": outage.endTime == nil
        ]) { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }

            let updated = Outage(
                id: outage.id,
                area: outage.area,
                startTime: outage.startTime,
                endTime: outage.endTime,
                durationMinutes: minutes,
                isActive: outage.endTime == nil
            )
            self?.replaceOutage(updated)
            if updated.isActive { self?.activeOutage = updated }
            self?.errorMessage = ""
        }
    }

    func deleteOutage(outage: Outage) {
        guard let collection = outageCollection else { return }
        collection.document(outage.id).delete { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            self?.outages.removeAll(where: { $0.id == outage.id })
            if self?.activeOutage?.id == outage.id { self?.activeOutage = nil }
            Analytics.logEvent("outage_deleted", parameters: ["area": outage.area])
        }
    }

    func clearData() {
        outages = []
        activeOutage = nil
        errorMessage = ""
    }

    func todayTotalMinutes() -> Int {
        let startOfToday = Calendar.current.startOfDay(for: Date())
        return outages.filter { $0.startTime >= startOfToday }.reduce(0) { total, outage in
            if outage.isActive {
                return total + max(0, Int(Date().timeIntervalSince(outage.startTime) / 60))
            }
            return total + outage.durationMinutes
        }
    }

    func weekCount() -> Int {
        let weekStart = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return outages.filter { $0.startTime >= weekStart }.count
    }

    func formatDuration(minutes: Int) -> String {
        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        return hours > 0 ? "\(hours)h \(remainingMinutes)m" : "\(remainingMinutes)m"
    }

    func formatTimer(seconds: Int) -> String {
        let safeSeconds = max(0, seconds)
        let hours = safeSeconds / 3600
        let minutes = (safeSeconds % 3600) / 60
        let seconds = safeSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    private func replaceOutage(_ outage: Outage) {
        if let index = outages.firstIndex(where: { $0.id == outage.id }) {
            outages[index] = outage
        } else {
            outages.insert(outage, at: 0)
        }
        outages.sort { $0.startTime > $1.startTime }
    }
}
