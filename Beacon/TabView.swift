

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Utforsk", systemImage: "map") {
                MapView()
            }
            Tab("Mine sider", systemImage: "person") {
                MapView()
            }
        }
    }
}

#Preview {
    MainTabView()
}
