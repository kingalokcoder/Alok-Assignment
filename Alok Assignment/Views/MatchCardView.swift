import SwiftUI

struct MatchCardView: View {
    let profile: UserProfile
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            profileHeader
            profileDetails
            Divider().padding(.horizontal, 20)
            actionSection
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(profile.name), \(profile.city), \(profile.company)")
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.45, blue: 0.55),
                    Color(red: 0.60, green: 0.40, blue: 0.85)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 130)

            profileImage
                .offset(y: 45)
        }
        .padding(.bottom, 50)
    }

    private var profileImage: some View {
        AsyncImage(url: profile.imageURL) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .foregroundStyle(.white.opacity(0.8))
            default:
                ProgressView()
                    .tint(.white)
            }
        }
        .frame(width: 96, height: 96)
        .background(Color.gray.opacity(0.2))
        .clipShape(Circle())
        .overlay(Circle().stroke(.white, lineWidth: 3))
        .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
    }

    // MARK: - Profile Details

    private var profileDetails: some View {
        VStack(spacing: 10) {
            Text(profile.name)
                .font(.title3.bold())
                .foregroundStyle(.primary)

            HStack(spacing: 16) {
                Label(profile.city, systemImage: "mappin.circle.fill")
                Label(profile.company, systemImage: "building.2.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            VStack(spacing: 6) {
                Label(profile.email, systemImage: "envelope.fill")
                    .lineLimit(1)
                Label(profile.phone, systemImage: "phone.fill")
                    .lineLimit(1)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
    }

    // MARK: - Actions

    @ViewBuilder
    private var actionSection: some View {
        if profile.matchStatus == .pending {
            pendingActions
        } else {
            statusBadge
        }
    }

    private var pendingActions: some View {
        HStack(spacing: 16) {
            Button(action: onDecline) {
                Label("Decline", systemImage: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.red, .red.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
            }
            .accessibilityHint("Decline match with \(profile.name)")

            Button(action: onAccept) {
                Label("Accept", systemImage: "checkmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.green, .green.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
            }
            .accessibilityHint("Accept match with \(profile.name)")
        }
        .padding(16)
    }

    private var statusBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: profile.matchStatus == .accepted
                  ? "checkmark.seal.fill"
                  : "xmark.seal.fill")
                .font(.title3)

            Text(profile.matchStatus == .accepted
                 ? "Member Accepted"
                 : "Member Declined")
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(profile.matchStatus == .accepted ? .green : .red)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            (profile.matchStatus == .accepted ? Color.green : Color.red)
                .opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .padding(16)
        .accessibilityLabel(profile.matchStatus == .accepted
                            ? "Member Accepted"
                            : "Member Declined")
    }
}

// MARK: - Previews

#Preview("Pending") {
    MatchCardView(
        profile: UserProfile(
            id: 1, name: "Jane Cooper", email: "jane@example.com",
            phone: "+1 234 567 890", city: "New York", company: "Acme Corp",
            matchStatus: .pending,
            imageURL: URL(string: "https://randomuser.me/api/portraits/women/44.jpg")
        ),
        onAccept: {},
        onDecline: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Accepted") {
    MatchCardView(
        profile: UserProfile(
            id: 2, name: "John Smith", email: "john@example.com",
            phone: "+1 987 654 321", city: "San Francisco", company: "Tech Inc",
            matchStatus: .accepted,
            imageURL: nil
        ),
        onAccept: {},
        onDecline: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Declined") {
    MatchCardView(
        profile: UserProfile(
            id: 3, name: "Emily Davis", email: "emily@example.com",
            phone: "+1 555 123 456", city: "Chicago", company: "Design Co",
            matchStatus: .declined,
            imageURL: nil
        ),
        onAccept: {},
        onDecline: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
