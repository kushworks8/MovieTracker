import SwiftUI

/// A labeled toggle button for the detail screen's action bar. Shows an
/// outlined icon when inactive and a filled, tinted icon when active.
struct SavedActionButton: View {
    let title: String
    let systemImage: String
    let isActive: Bool
    var activeColor: Color = .accentColor
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    // One symbol name, filled or not based on state.
                    .symbolVariants(isActive ? .fill : .none)
                    .font(.title3)
                Text(title)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                isActive ? activeColor.opacity(0.15) : Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .foregroundStyle(isActive ? activeColor : .primary)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }
}
