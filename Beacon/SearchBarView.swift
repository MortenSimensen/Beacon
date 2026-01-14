

import SwiftUI

struct SearchBarView: View {

    @Binding var searchText: String
    @Binding var radius: Double
    var onSearch: () -> Void
    var onClear: () -> Void

    
    var body: some View {
        VStack(spacing: 12){
            HStack{
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.beaconDark)
                TextField("Søk...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                if !searchText.isEmpty{
                    Button(action: onClear){
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.beaconDark)
                    }
                }
                
            }
            .padding()
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4){
                HStack{
                    Text("Radius for søk:")
                    Spacer()
                    Text("\(String(format: "%.1f", radius)) km")
                        .foregroundStyle(.beaconOrange)
                        .bold()
                }
                
                Slider(value: $radius, in: 1...5, step: 0.2)
                    
            }
        }
        .padding()
    }
}


#Preview {
    SearchBarView(
        searchText: .constant(""),
        radius: .constant(5.0),
        onSearch: { print("Searching...") },
        onClear: { print("Cleared!") }
)}
