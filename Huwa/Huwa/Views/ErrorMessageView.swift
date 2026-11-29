//
//  ErrorMessageView.Swift
//

import SwiftUI

extension View {
    /// Shows an alert whenever input is not empty, and clears it when dismissed.
    func errorAlert(_ message: Binding<String?>, title: String = "Something went wrong") -> some View {
        alert(title, isPresented: Binding(
            get: { message.wrappedValue != nil },
            set: { isShown in if !isShown { message.wrappedValue = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message.wrappedValue ?? "")
        }
    }
}

#Preview("errorAlert") {
    @Previewable @State var error: String? = nil
    Button("Show error") { error = "Could not load activities." }
        .buttonStyle(.huwa(.primary, fullWidth: false))
        .errorAlert($error)
}
