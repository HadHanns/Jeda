import SwiftUI

enum AppTheme {
    static let pagePadding: CGFloat = 16
    static let cardCornerRadius: CGFloat = 16
    static let buttonCornerRadius: CGFloat = 14
    static let minTapHeight: CGFloat = 60

    static func color(for state: MotorState) -> Color {
        switch state {
        case .on:
            return Color(red: 0.086, green: 0.396, blue: 0.204) // #166534
        case .off:
            return Color(red: 0.604, green: 0.204, blue: 0.071) // #9A3412
        case .dyskinesia:
            return Color(red: 0.118, green: 0.251, blue: 0.686) // #1E40AF
        }
    }

    static func icon(for state: MotorState) -> String {
        switch state {
        case .on: return "checkmark.circle.fill"
        case .off: return "pause.circle.fill"
        case .dyskinesia: return "waveform.path.ecg"
        }
    }

    static func title(for state: MotorState) -> String {
        switch state {
        case .on: return AppCopy.State.on
        case .off: return AppCopy.State.off
        case .dyskinesia: return AppCopy.State.dyskinesia
        }
    }
}

extension View {
    func jedaCard() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius)
            )
    }
}
