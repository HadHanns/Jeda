import SwiftUI

struct OnboardingView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "heart.text.square.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)

                        Text(AppCopy.Disclaimer.title)
                            .font(.largeTitle.bold())
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text(AppCopy.Disclaimer.body)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)

                        Divider()

                        Label(AppCopy.Settings.privacyNote, systemImage: "lock.shield")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .jedaCard()
                }
                .padding(.horizontal, AppTheme.pagePadding)
                .padding(.top, 24)
                .padding(.bottom, 16)
            }

            Button {
                settings.hasAcceptedDisclaimer = true
            } label: {
                Text(AppCopy.Disclaimer.acceptButton)
                    .font(.title3.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: AppTheme.minTapHeight)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
            .padding(.horizontal, AppTheme.pagePadding)
            .padding(.vertical, 16)
            .background(Color(.systemGroupedBackground))
            .accessibilityIdentifier("onboarding.acceptButton")
        }
        .background(Color(.systemGroupedBackground))
        .accessibilityElement(children: .contain)
    }
}
