
import SwiftUI

struct AreaSelectView: View {

    @Binding var selectedArea: String

    let areas: [Area]

    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""

    // Filter and sort the districts
    private var filteredAreas: [Area] {

        let sortedAreas = areas.sorted {
            $0.name < $1.name
        }

        if searchText.isEmpty {
            return sortedAreas
        }

        return sortedAreas.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {

        ZStack {

            AppColors.background
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 8) {

                Text("All 64 districts · Loaded from areas.json")
                    .font(.subheadline)
                    .foregroundColor(AppColors.grey)
                    .padding(.horizontal)

                // Search field
                HStack {

                    Image(systemName: "magnifyingglass")
                        .foregroundColor(AppColors.grey)

                    TextField(
                        "Search district",
                        text: $searchText
                    )
                }
                .padding(12)
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)

                // District list
                List(filteredAreas) { area in

                    Button {

                        selectedArea = area.name
                        dismiss()

                    } label: {

                        HStack(spacing: 14) {

                            Image(systemName: "mappin")
                                .foregroundColor(AppColors.grey)

                            Text(area.name)
                                .font(.headline)
                                .foregroundColor(AppColors.text)

                            Spacer()

                            if selectedArea == area.name {

                                Image(systemName: "checkmark")
                                    .font(.headline.bold())
                                    .foregroundColor(AppColors.text)
                                    .frame(width: 32, height: 32)
                                    .background(AppColors.yellow)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .listRowBackground(Color.white)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .padding(.top, 12)
        }
        .navigationTitle("Choose Area")
        .navigationBarTitleDisplayMode(.inline)
    }
}
