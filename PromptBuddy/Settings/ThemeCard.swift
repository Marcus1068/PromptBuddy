//
//  ThemeCard.swift
//  PromptBuddy
//

import SwiftUI

/// A selectable theme in Settings: a miniature window, name and description.
struct ThemeCard: View {
    let theme: AppTheme
    let isSelected: Bool
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading) {
                ThemeThumbnail(palette: theme.palette)

                HStack(alignment: .firstTextBaseline) {
                    Text(theme.displayName)
                        .font(.callout)
                        .bold()
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(theme.palette.accent)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                Text(theme.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(8)
            .background(.background.secondary, in: .rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        isSelected ? AnyShapeStyle(theme.palette.accent) : AnyShapeStyle(.separator),
                        lineWidth: isSelected ? 2.5 : 1
                    )
            }
            .scaleEffect(isHovering && !isSelected ? 1.02 : 1)
            .contentShape(.rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.snappy, value: isHovering)
        .animation(.snappy, value: isSelected)
        .accessibilityLabel(theme.displayName)
        .accessibilityHint(theme.summary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        ThemeCard(theme: .aurora, isSelected: true) {}
        ThemeCard(theme: .sunset, isSelected: false) {}
    }
    .padding()
    .frame(width: 400)
}
