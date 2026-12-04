import SwiftUI

extension View {
    /// VoiceOver semantics for a button whose title gives way to a spinner while its action runs.
    ///
    /// The faded-out title leaves the accessibility tree, and the spinner alone would be read as "1". This keeps the
    /// title as the label and reports the busy state as the value, the way `UIActivityIndicatorView` is announced.
    func dsLoadingAccessibility(title: String, isLoading: Bool) -> some View {
        accessibilityLabel(Text(title))
            .accessibilityValue(
                isLoading
                    ? Text("In progress", bundle: .module, comment: "VoiceOver value of a button waiting for its action.")
                    : Text(verbatim: "")
            )
            .accessibilityAddTraits(isLoading ? .updatesFrequently : [])
    }
}
