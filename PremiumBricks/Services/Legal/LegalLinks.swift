import Foundation

nonisolated enum LegalDocument: String, CaseIterable, Identifiable {
    case termsOfUse
    case privacyPolicy

    var id: String { rawValue }
}

protocol LegalLinksProviding: AnyObject {
    func url(for document: LegalDocument) -> URL
}

final class StaticLegalLinks: LegalLinksProviding {
    private let termsOfUse: URL
    private let privacyPolicy: URL

    init(termsOfUse: URL, privacyPolicy: URL) {
        self.termsOfUse = termsOfUse
        self.privacyPolicy = privacyPolicy
    }

    func url(for document: LegalDocument) -> URL {
        switch document {
        case .termsOfUse: termsOfUse
        case .privacyPolicy: privacyPolicy
        }
    }
}
