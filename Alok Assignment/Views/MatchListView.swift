import SwiftUI

struct MatchListView: View {
    @State private var viewModel = MatchListViewModel()
    @State private var networkMonitor = NetworkMonitor.shared

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                content
            }
            .navigationTitle("MatchMate")
            .toolbar { toolbarContent }
            .task { await viewModel.loadMatches() }
            .refreshable { await viewModel.loadMatches() }
            .onChange(of: networkMonitor.isConnected) { wasConnected, isConnected in
                guard !wasConnected, isConnected else { return }
                Task { await viewModel.loadMatches() }
            }
        }
    }
}

// MARK: - Content Routing

private extension MatchListView {

    @ViewBuilder
    var content: some View {
        switch viewModel.viewState {
        case .loading:
            LoadingStateView()
        case .loaded:
            matchList
        case .error(let appError):
            ErrorStateView(error: appError) {
                Task { await viewModel.loadMatches() }
            }
        }
    }
}

// MARK: - Match List

private extension MatchListView {

    var matchList: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(viewModel.profiles) { profile in
                    matchCard(for: profile)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    func matchCard(for profile: UserProfile) -> some View {
        MatchCardView(
            profile: profile,
            onAccept: {
                withAnimation(.spring(duration: 0.35)) {
                    viewModel.acceptMatch(profile)
                }
            },
            onDecline: {
                withAnimation(.spring(duration: 0.35)) {
                    viewModel.declineMatch(profile)
                }
            }
        )
    }
}

// MARK: - Toolbar

private extension MatchListView {

    @ToolbarContentBuilder
    var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if !networkMonitor.isConnected {
                OfflineBadge()
            }
        }
    }
}
