import SwiftUI

/// The forVEX button. One primary per screen.
public struct CoreButton: View {
    public enum Role: Sendable {
        /// Dark label on the accent: about 7:1, where white would reach about 2.9:1.
        case primary
        case secondary
        case quiet
        /// Deletes or erases something. Red text on a quiet red wash.
        case destructive
    }

    private let title: String
    private let systemImage: String?
    private let role: Role
    private let expands: Bool
    private let isLoading: Bool
    private let identifier: String?
    private let action: () -> Void

    @Environment(\.corePalette) private var palette
    @Environment(\.isEnabled) private var isEnabled

    public init(
        title: String,
        systemImage: String? = nil,
        role: Role = .primary,
        expands: Bool = false,
        isLoading: Bool = false,
        identifier: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.expands = expands
        self.isLoading = isLoading
        self.identifier = identifier
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                Group {
                    if let systemImage {
                        Label(title, systemImage: systemImage)
                    } else {
                        Text(title)
                    }
                }
                .coreFont(15, .semibold)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(foreground)
                }
            }
            .foregroundStyle(foreground)
            .frame(maxWidth: expands ? .infinity : nil)
            .frame(minHeight: CoreTap.minimum)
            .padding(.horizontal, 16)
            .background(background, in: shape)
            .overlay(shape.strokeBorder(border, lineWidth: hasBorder ? 1 : 0))
            .contentShape(shape)
        }
        .buttonStyle(CorePressableStyle())
        .disabled(isLoading)
        .modifier(OptionalIdentifier(identifier: identifier))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: CoreRadius.button, style: .continuous)
    }

    // A disabled button keeps a readable label on a surface fill, so it reads as off
    // rather than vanishing.
    private var foreground: Color {
        if !isEnabled { return palette.textTertiary }
        return switch role {
        case .primary: palette.onAccent
        case .secondary: palette.text
        case .quiet: palette.textSecondary
        case .destructive: palette.dangerInk
        }
    }

    private var background: Color {
        if !isEnabled { return role == .quiet ? .clear : palette.surface2 }
        return switch role {
        case .primary: palette.accent
        case .secondary: palette.surface
        case .quiet: .clear
        case .destructive: palette.danger.opacity(0.1)
        }
    }

    private var hasBorder: Bool {
        role == .secondary || role == .destructive || (!isEnabled && role == .primary)
    }

    private var border: Color {
        switch role {
        case .destructive where isEnabled: palette.danger.opacity(0.35)
        default: palette.border
        }
    }
}

/// An icon-only control with a full 44 pt hit area, however small the glyph draws.
/// It always carries a VoiceOver label.
public struct CoreIconButton: View {
    private let systemImage: String
    private let accessibilityLabel: String
    private let tint: Color?
    private let action: () -> Void
    @Environment(\.corePalette) private var palette

    public init(systemImage: String, accessibilityLabel: String, tint: Color? = nil, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .coreIcon(CoreIconSize.inline)
                .foregroundStyle(tint ?? palette.textSecondary)
                .frame(minWidth: CoreTap.minimum, minHeight: CoreTap.minimum)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// A small status pill: a dot and a word, so it reads without colour.
public struct CoreBadge: View {
    public enum Tone: Sendable {
        case neutral
        case positive
        case warning
        case danger
        case accent
    }

    private let text: String
    private let tone: Tone
    @Environment(\.corePalette) private var palette

    public init(text: String, tone: Tone = .neutral) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(ink)
                .frame(width: 6, height: 6)
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundStyle(ink)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(ink.opacity(0.16), in: Capsule())
        .accessibilityElement(children: .combine)
    }

    private var ink: Color {
        switch tone {
        case .neutral: palette.textSecondary
        case .positive: palette.positiveInk
        case .warning: palette.warningInk
        case .danger: palette.dangerInk
        case .accent: palette.accentInk
        }
    }
}

/// Adds an accessibility identifier only when one is given.
public struct OptionalIdentifier: ViewModifier {
    private let identifier: String?

    public init(identifier: String?) {
        self.identifier = identifier
    }

    @ViewBuilder
    public func body(content: Content) -> some View {
        if let identifier, !identifier.isEmpty {
            content.accessibilityIdentifier(identifier)
        } else {
            content
        }
    }
}
