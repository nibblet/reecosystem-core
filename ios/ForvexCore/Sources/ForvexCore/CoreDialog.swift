import SwiftUI

// A centred dialog and the confirmation pattern built on it. For a choice among actions on an
// item, use the system `.confirmationDialog`; use these when the owner must read a sentence
// before agreeing, above all before something is deleted.

/// A modal card over a dimmed screen: title, message, a secondary and a primary button, and a
/// close button. Tapping outside or pressing Escape closes it.
public struct CoreDialog: View {
    private let title: String
    private let message: String
    private let secondaryTitle: String
    private let primaryTitle: String
    private let primaryRole: CoreButton.Role
    private let onSecondary: () -> Void
    private let onPrimary: () -> Void
    private let onClose: () -> Void

    @Environment(\.corePalette) private var palette

    public init(
        title: String,
        message: String,
        secondaryTitle: String,
        primaryTitle: String,
        primaryRole: CoreButton.Role = .primary,
        onSecondary: @escaping () -> Void,
        onPrimary: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.secondaryTitle = secondaryTitle
        self.primaryTitle = primaryTitle
        self.primaryRole = primaryRole
        self.onSecondary = onSecondary
        self.onPrimary = onPrimary
        self.onClose = onClose
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    Text(title)
                        .coreFont(18, .semibold)
                        .foregroundStyle(palette.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 8)
                    CoreIconButton(systemImage: "xmark", accessibilityLabel: "Close", tint: palette.textSecondary, action: onClose)
                }
                Text(message)
                    .coreFont(14)
                    .foregroundStyle(palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        Spacer(minLength: 0)
                        CoreButton(title: secondaryTitle, role: .secondary, action: onSecondary)
                        CoreButton(title: primaryTitle, role: primaryRole, action: onPrimary)
                    }
                    // Large text: stack the buttons, the primary on top.
                    VStack(spacing: 8) {
                        CoreButton(title: primaryTitle, role: primaryRole, expands: true, action: onPrimary)
                        CoreButton(title: secondaryTitle, role: .secondary, expands: true, action: onSecondary)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: 460)
            .background {
                // The surface is see-through; the canvas underneath keeps the card solid.
                let card = RoundedRectangle(cornerRadius: CoreRadius.large, style: .continuous)
                ZStack {
                    card.fill(palette.canvas)
                    card.fill(palette.surface2)
                    card.strokeBorder(palette.border, lineWidth: 1)
                }
            }
            .corePanelShadow()
            .padding(.horizontal, 24)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, onClose)
        }
        .background {
            Button("", action: onClose)
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}

/// What a confirmation says. Destructive copy names what goes, what stays, and that it can't
/// be undone; the confirm button repeats the verb ("Delete scan"), never "OK" or "Yes".
public struct CoreConfirmation: Sendable {
    public let title: String
    public let message: String
    public let confirmTitle: String
    public let cancelTitle: String
    public let isDestructive: Bool

    public init(title: String, message: String, confirmTitle: String, cancelTitle: String = "Cancel", isDestructive: Bool = true) {
        self.title = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.cancelTitle = cancelTitle
        self.isDestructive = isDestructive
    }
}

extension View {
    /// Asks before an action with a `CoreDialog`. Cancel, the close button, tapping outside and
    /// Escape all dismiss without acting; only the confirm button runs `action`.
    public func coreConfirm(
        isPresented: Binding<Bool>,
        _ confirmation: CoreConfirmation,
        action: @escaping () -> Void
    ) -> some View {
        modifier(CoreConfirmModifier(isPresented: isPresented, confirmation: confirmation, action: action))
    }
}

private struct CoreConfirmModifier: ViewModifier {
    @Binding var isPresented: Bool
    let confirmation: CoreConfirmation
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    CoreDialog(
                        title: confirmation.title,
                        message: confirmation.message,
                        secondaryTitle: confirmation.cancelTitle,
                        primaryTitle: confirmation.confirmTitle,
                        primaryRole: confirmation.isDestructive ? .destructive : .primary,
                        onSecondary: { isPresented = false },
                        onPrimary: {
                            isPresented = false
                            action()
                        },
                        onClose: { isPresented = false }
                    )
                    .transition(.opacity)
                }
            }
            .animation(CoreMotion.animation(reduceMotion: reduceMotion), value: isPresented)
    }
}
