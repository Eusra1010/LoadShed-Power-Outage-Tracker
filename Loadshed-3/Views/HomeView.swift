import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @EnvironmentObject private var outageViewModel: OutageViewModel
    @State private var selectedArea = "Khulna"
    @State private var now = Date()
    @State private var timer: Timer?

    private var isPowerOff: Bool { outageViewModel.activeOutage != nil }
    private var pageBackground: Color { isPowerOff ? AppColors.dark : AppColors.background }
    private var mainText: Color { isPowerOff ? .white : AppColors.text }

    var body: some View {
        ZStack {
            pageBackground.ignoresSafeArea()
            VStack(spacing: 22) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome back")
                            .foregroundColor(isPowerOff ? .gray : AppColors.grey)
                        Text("Hi!")
                            .font(.largeTitle.bold())
                            .foregroundColor(mainText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Button {
                        outageViewModel.clearData()
                        authViewModel.logout()
                    } label: {
                        Image(systemName: "power")
                            .font(.title2)
                            .foregroundColor(mainText)
                            .frame(width: 54, height: 54)
                            .background(isPowerOff ? AppColors.darkCard : .white)
                            .cornerRadius(18)
                    }
                }

                NavigationLink(destination: AreaSelectView(selectedArea: $selectedArea, areas: outageViewModel.areas)) {
                    HStack(spacing: 8) {
                        Image(systemName: "mappin")
                            .foregroundColor(AppColors.yellow)
                        Text(selectedArea).fontWeight(.semibold)
                        Text("· Change").foregroundColor(isPowerOff ? .gray : AppColors.grey)
                    }
                    .foregroundColor(mainText)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(isPowerOff ? AppColors.darkCard : .white)
                    .cornerRadius(24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 12) {
                    Button {
                        if isPowerOff {
                            outageViewModel.powerBack()
                        } else {
                            outageViewModel.powerGone(area: selectedArea)
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isPowerOff ? AppColors.green : AppColors.yellow)
                                .frame(width: 190, height: 190)
                            Image(systemName: isPowerOff ? "lightbulb.fill" : "bolt.fill")
                                .font(.system(size: 76, weight: .bold))
                                .foregroundColor(AppColors.text)
                        }
                    }

                    Text(isPowerOff ? "POWER BACK" : "POWER GONE")
                        .font(.title.bold())
                        .foregroundColor(mainText)

                    if let active = outageViewModel.activeOutage {
                        Text("Power gone for")
                            .foregroundColor(.gray)
                        Text(outageViewModel.formatTimer(seconds: Int(now.timeIntervalSince(active.startTime))))
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.yellow)
                        Text("Started at \(active.startTime.formatted(date: .omitted, time: .shortened))")
                            .foregroundColor(.gray)
                    } else {
                        Text("Tap when the electricity goes off")
                            .foregroundColor(AppColors.grey)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

                HStack(spacing: 14) {
                    statisticCard(title: "Today", value: outageViewModel.formatDuration(minutes: outageViewModel.todayTotalMinutes()))
                    statisticCard(title: "This week", value: "\(outageViewModel.weekCount()) cuts")
                }

                NavigationLink(destination: HistoryView()) {
                    Text("View History  →")
                        .font(.headline.bold())
                        .foregroundColor(isPowerOff ? AppColors.text : .white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(isPowerOff ? AppColors.yellow : AppColors.text)
                        .cornerRadius(15)
                }

                if !outageViewModel.errorMessage.isEmpty {
                    Text(outageViewModel.errorMessage)
                        .font(.footnote)
                        .foregroundColor(AppColors.red)
                }
            }
            .padding(24)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            outageViewModel.loadAreas()
            outageViewModel.loadOutages()
            now = Date()
            startTimerIfNeeded()
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
        .onChange(of: outageViewModel.activeOutage?.id) { _ in
            if isPowerOff { startTimerIfNeeded() }
            else { timer?.invalidate(); timer = nil }
        }
    }

    private func statisticCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(isPowerOff ? .gray : AppColors.grey)
            Text(value)
                .font(.title2.bold())
                .foregroundColor(mainText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(isPowerOff ? AppColors.darkCard : .white)
        .cornerRadius(18)
    }

    private func startTimerIfNeeded() {
        guard isPowerOff, timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            now = Date()
        }
    }
}
