import SwiftUI

struct ErrorStateView: View {
    let error: AppError
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            icon
            messaging
            retryButton
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var icon: some View {
        Image(systemName: error.systemImage)
            .font(.system(size: 60))
            .foregroundStyle(iconColor)
    }

    private var messaging: some View {
        VStack(spacing: 8) {
            Text(error.title)
                .font(.title2.bold())

            Text(error.message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var retryButton: some View {
        Button(action: onRetry) {
            Label("Try Again", systemImage: "arrow.clockwise")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
        }
        .buttonStyle(.borderedProminent)
        .tint(.pink)
    }

    private var iconColor: Color {
        switch error {
        case .noInternet:  return .orange
        case .serverError: return .red
        case .noData:      return .pink.opacity(0.6)
        }
    }
}
