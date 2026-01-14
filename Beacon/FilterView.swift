

import SwiftUI

struct FilterView: View {
    @Binding var sortOption: SortOption
    @Binding var showFavoritesOnly: Bool
    var body: some View {
        VStack(spacing: 12) {
            // Sort picker
            VStack(alignment: .leading, spacing: 4) {
                Text("Sorter etter:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Picker("Sortering", selection: $sortOption) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
            }
                        Toggle("Kun favoritter", isOn: $showFavoritesOnly)
                .toggleStyle(SwitchToggleStyle(tint: .orange))
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .cornerRadius(10)
    }
}
#Preview {
    FilterView(
        sortOption: .constant(.distance),
        showFavoritesOnly: .constant(false)
    )
}
