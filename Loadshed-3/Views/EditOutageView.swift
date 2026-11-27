import SwiftUI

struct EditOutageView: View {
    let outage: Outage
    @EnvironmentObject private var outageViewModel: OutageViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var area: String
    @State private var startDate: Date
    @State private var endDate: Date

    init(outage: Outage) {
        self.outage = outage
        _area = State(initialValue: outage.area)
        _startDate = State(initialValue: outage.startTime)
        _endDate = State(initialValue: outage.endTime ?? Date())
    }

    private var previewMinutes: Int {
        max(0, Int(endDate.timeIntervalSince(startDate) / 60))
    }

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            VStack(spacing: 18) {
                VStack(spacing: 14) {
                    Picker("Area", selection: $area) {
                        ForEach(outageViewModel.areas) { item in
                            Text(item.name).tag(item.name)
                        }
                    }
                    .pickerStyle(.menu)

                    Divider()
                    DatePicker("Power off", selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                    Divider()
                    DatePicker("Power on", selection: $endDate, displayedComponents: [.date, .hourAndMinute])
                        .disabled(outage.isActive)
                    if outage.isActive {
                        Text("This outage is still active. Use POWER BACK on the home screen to finish it.")
                            .font(.footnote)
                            .foregroundColor(AppColors.grey)
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(20)

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Duration").fontWeight(.bold)
                        Text("Calculated automatically").font(.caption).foregroundColor(AppColors.grey)
                    }
                    Spacer()
                    Text(outageViewModel.formatDuration(minutes: outage.isActive ? 0 : previewMinutes))
                        .font(.title2.bold())
                        .foregroundColor(AppColors.text)
                }
                .padding(18)
                .background(AppColors.yellow.opacity(0.22))
                .cornerRadius(16)

                if !outageViewModel.errorMessage.isEmpty {
                    Text(outageViewModel.errorMessage).font(.footnote).foregroundColor(AppColors.red)
                }

                Button {
                    let edited = Outage(
                        id: outage.id,
                        area: area,
                        startTime: startDate,
                        endTime: outage.isActive ? nil : endDate,
                        durationMinutes: outage.isActive ? 0 : previewMinutes,
                        isActive: outage.isActive
                    )
                    outageViewModel.updateOutage(outage: edited)
                    dismiss()
                } label: {
                    Text("Save Changes")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(AppColors.text)
                        .cornerRadius(15)
                }
                .disabled(startDate > Date() || (!outage.isActive && endDate < startDate))
                Spacer(minLength: 0)
            }
            .padding(22)
        }
        .navigationTitle("Edit Outage")
        .navigationBarTitleDisplayMode(.inline)
    }
}
