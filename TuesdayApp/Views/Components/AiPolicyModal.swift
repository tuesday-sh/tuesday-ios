import SwiftUI

/// Persists one-time acknowledgment of the AI Use & Data Privacy disclosure
/// shown on the user's first visit to Add Device.
public enum AiPolicyStore {
    public static let storageKey = "tuesday_ai_policy_acknowledged_v1"

    public static var isAcknowledged: Bool {
        UserDefaults.standard.bool(forKey: storageKey)
    }

    public static func markAcknowledged() {
        UserDefaults.standard.set(true, forKey: storageKey)
    }

    public static func reset() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}

/// Centered AI Use & Data Privacy disclosure modal (single "OK" button).
/// Shown once on first visit to Add Device, and re-accessible anytime
/// from Settings -> Legal & Support -> AI Use & Data Privacy.
public struct AiPolicyModalCard: View {
    public let palette: BrandPalette
    public let isStn: Bool
    public let onAcknowledge: () -> Void

    @Environment(\.openURL) private var openURL

    public init(
        palette: BrandPalette,
        isStn: Bool,
        onAcknowledge: @escaping () -> Void
    ) {
        self.palette = palette
        self.isStn = isStn
        self.onAcknowledge = onAcknowledge
    }

    private var appName: String {
        isStn ? "SureThingNet" : "Tuesday.sh"
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("AI USE & DATA PRIVACY")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.accentText)
                        .tracking(0.6)

                    Text("How \(appName) Uses AI")
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundColor(palette.textPrimary)
                        .accessibilityIdentifier("aiPolicyModalTitle")
                }

                ViewThatFits(in: .vertical) {
                    policyDetailsContent
                    ScrollView(.vertical, showsIndicators: true) {
                        policyDetailsContent
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }

                HStack {
                    Text("Review anytime in Settings.")
                        .font(.system(size: 12))
                        .foregroundColor(palette.textMuted)
                    Spacer()
                    Button(action: {
                        if let url = URL(string: "https://tuesday.sh/privacy") {
                            openURL(url)
                        }
                    }) {
                        Text("Full Privacy Policy ↗")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(palette.accentText)
                    }
                    .buttonStyle(.plain)
                    .uiAction("openPrivacyPolicy")
                }
                .padding(.horizontal, 2)

                Button(action: {
                    AiPolicyStore.markAcknowledged()
                    onAcknowledge()
                }) {
                    Text("OK")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(isStn ? .white : Color(red: 0.04, green: 0.05, blue: 0.06))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(palette.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("aiPolicyModalOkButton")
                .uiAction("acknowledgeAiPolicy")
            }
            .padding(18)
            .frame(maxWidth: 420)
            .fixedSize(horizontal: false, vertical: false)
            .background(palette.bg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(palette.borderStrong, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.55), radius: 28, x: 0, y: 12)
            .uiSlot("ai-policy-modal")
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .uiComponent("AiPolicyModal")
    }

    @ViewBuilder
    private var policyDetailsContent: some View {
        VStack(alignment: .leading, spacing: 11) {
            Text("\(appName) offers optional AI-assisted hardware identification. By using photo or clue search, you agree to the following:")
                .font(.system(size: 13.5))
                .foregroundColor(palette.textMuted)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 9) {
                policyRow(
                    title: "Third-party AI partners:",
                    body: "Photos and optional device clues are sent via our server to Elastix.ai and Google Gemini to identify your hardware model."
                )

                Divider()
                    .overlay(palette.border)

                policyRow(
                    title: "What is sent:",
                    body: "Only the hardware photo(s) and clues you submit—never your name, email, location, or photo library."
                )

                Divider()
                    .overlay(palette.border)

                policyRow(
                    title: "Not stored or used for training:",
                    body: "Photos are processed in temporary memory only and deleted right away. Using AI is optional—Manual Entry and Barcode Scan are always available."
                )
            }
            .padding(12)
            .background(palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(palette.border, lineWidth: 1)
            )
        }
    }

    @ViewBuilder
    private func policyRow(title: String, body: String) -> some View {
        (
            Text(title + " ")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(palette.textPrimary)
            + Text(body)
                .font(.system(size: 13))
                .foregroundColor(palette.textMuted)
        )
        .lineSpacing(2.5)
        .fixedSize(horizontal: false, vertical: true)
    }
}

public extension View {
    func aiPolicyModal(
        isPresented: Binding<Bool>,
        palette: BrandPalette,
        isStn: Bool
    ) -> some View {
        self.overlay {
            if isPresented.wrappedValue {
                AiPolicyModalCard(
                    palette: palette,
                    isStn: isStn,
                    onAcknowledge: { isPresented.wrappedValue = false }
                )
                .transition(.opacity)
                .zIndex(999)
            }
        }
        .animation(.easeInOut(duration: 0.18), value: isPresented.wrappedValue)
    }
}
