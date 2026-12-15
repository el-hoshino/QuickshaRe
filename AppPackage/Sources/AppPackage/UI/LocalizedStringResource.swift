import Foundation

extension LocalizedStringResource {
    /// Looks up interface text in AppPackage for both the app and its share extension.
    static func module(_ keyAndValue: String.LocalizationValue) -> Self {
        Self(keyAndValue, bundle: .module)
    }
}
