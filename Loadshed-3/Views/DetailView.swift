import SwiftUI

struct DetailView: View {
    let outage: Outage
    @EnvironmentObject private var outageViewModel: OutageViewModel
    @Environment(\.dismiss) private var dismiss

    private var currentOutage: Outage {
        outageViewModel.outages.first(where: { $0.id == outage.id }) ?? outage
    }

    private var displayedMinutes: Int {
        if currentOutage.isActive {
            return max(0, Int(Date().timeIntervalSince(currentOutage.startTime) / 60))
        }
        return currentOutage.durationMinutes
    }

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            VStack(spacing: 20) {
                VStack(spacing: 16) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(AppColors.text)
                        .frame(width: 82, height: 82)
                        .background(AppColors.yellow)
                        .clipShape(Circle())
                    Text(outageViewModel.formatDuration(minutes: displayedMinutes))
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(AppColors.text)
                    Text("Total outage time").foregroundColor(AppColors.grey)
                    Divider().padding(.vertical, 8)
                    infoRow(icon: "mappin", title: "Area", value: currentOutage.area)
                    infoRow(icon: "bolt.slash", title: "Power off", value: currentOutage.startTime.formatted(date: .omitted, time: .shortened))
                    infoRow(icon: "lightbulb", title: "Power on", value: currentOutage.endTime?.formatted(date: .omitted, time: .shortened) ?? "Still ongoing")
                    infoRow(icon: "calendar", title: "Date", value: currentOutage.startTime.formatted(date: .abbreviated, time: .omitted))
                }
                .padding(22)
                .background(Color.white)
                .cornerRadius(22)

                HStack(spacing: 12) {
                    NavigationLink(destination: EditOutageView(outage: currentOutage)) {
                        Label("Edit", systemImage: "pencil")
                            .font(.headline.bold())
                            .foregroundColor(AppColors.text)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(AppColors.yellow)
                            .cornerRadius(15)
                    }
                    Button {
                        outageViewModel.deleteOutage(outage: currentOutage)
                        dismiss()
                    } label: {
                        Label("Delete", systemImage: "trash")
                            .font(.headline.bold())
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(AppColors.red)
                            .cornerRadius(15)
                    }
                }
            }
            .padding(22)
        }
        .navigationTitle("Outage Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(AppColors.grey)
                .frame(width: 36, height: 36)
                .background(AppColors.background)
                .cornerRadius(10)
            Text(title).foregroundColor(AppColors.grey)
            Spacer()
            Text(value).fontWeight(.semibold).foregroundColor(AppColors.text)
        }
    }
}
