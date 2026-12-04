#if DEBUG
import DesignSystem
import SwiftUI

/// Developer menu (shake to open). Chooses how the stub store answers, so every paywall state can be
/// reached by hand from a running build.
///
/// It's internal tooling, so it uses stock `Form` controls on purpose; product UI goes through the design system.
struct DebugMenuView: View {
    @ObservedObject var scenarios: PurchaseScenarioStore
    let onRestartPaywall: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    picker("Plans", selection: $scenarios.products, options: ProductsScenario.allCases)
                    picker("Purchase", selection: $scenarios.purchase, options: PurchaseScenario.allCases)
                    picker("Restore", selection: $scenarios.restore, options: RestoreScenario.allCases)
                    picker("Latency", selection: $scenarios.latency, options: StubLatency.allCases)
                } header: {
                    Text(verbatim: "Stub store")
                } footer: {
                    Text(verbatim: "Applies to the next request. Restart the paywall to replay plan loading.")
                }

                Section {
                    Button {
                        onRestartPaywall()
                        dismiss()
                    } label: {
                        Text(verbatim: "Restart paywall")
                    }
                    NavigationLink {
                        DSGalleryView()
                            .navigationTitle(Text(verbatim: "Design System"))
                    } label: {
                        Text(verbatim: "Design system gallery")
                    }
                }
            }
            .navigationTitle(Text(verbatim: "Debug"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text(verbatim: "Done")
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func picker<Option: Identifiable & RawRepresentable & Hashable>(
        _ title: String,
        selection: Binding<Option>,
        options: [Option]
    ) -> some View where Option.RawValue == String {
        Picker(selection: selection) {
            ForEach(options) { option in
                Text(verbatim: option.rawValue).tag(option)
            }
        } label: {
            Text(verbatim: title)
        }
        .accessibilityIdentifier("debug.\(title.lowercased())")
    }
}
#endif
