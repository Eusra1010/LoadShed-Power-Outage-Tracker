import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var outageViewModel: OutageViewModel

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 16) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.title2)
                    Text("History")
                        .font(.largeTitle.bold())
                }
                .foregroundColor(AppColors.text)
                .padding(.horizontal)

                HStack(spacing: 14) {
                    legendDot(color: AppColors.green, text: "Under 30m")
                    legendDot(color: AppColors.orange, text: "30m–1h")
                    legendDot(color: AppColors.red, text: "Over 1h")
                }
                .font(.caption.weight(.medium))
                .padding(.horizontal)

                List(outageViewModel.outages) { outage in
                    NavigationLink(destination: DetailView(outage: outage)) {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(colorForDuration(outage.durationMinutes, isActive: outage.isActive))
                                .frame(width: 15, height: 15)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(outage.area).font(.headline).foregroundColor(AppColors.text)
                                Text(outage.startTime.formatted(date: .abbreviated, time: .shortened))
                                    .font(.subheadline)
                                    .foregroundColor(AppColors.grey)
                            }
                            Spacer()
                            Text(outage.isActive ? "Ongoing" : outageViewModel.formatDuration(minutes: outage.durationMinutes))
                                .font(.headline.bold())
                                .foregroundColor(AppColors.text)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 8)
                        .background(Color.white)
                        .cornerRadius(18)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .padding(.top, 12)
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { outageViewModel.loadOutages() }
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(text).foregroundColor(AppColors.grey)
        }
    }

    private func colorForDuration(_ minutes: Int, isActive: Bool) -> Color {
        if isActive { return AppColors.orange }
        if minutes < 30 { return AppColors.green }
        if minutes <= 60 { return AppColors.orange }
        return AppColors.red
    }
}
