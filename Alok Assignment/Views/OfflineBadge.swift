import SwiftUI

struct OfflineBadge: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "wifi.slash")
            Text("Offline")
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(.orange)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.orange.opacity(0.12), in: Capsule())
    }
}
