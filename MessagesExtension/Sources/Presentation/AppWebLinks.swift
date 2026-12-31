import Foundation

enum AppWebLinks {
    static let productURL = validatedURL("https://ksharda.me/unluckysevens")
    static let privacyPolicyURL = validatedURL("https://ksharda.me/unluckysevens/privacy")

    static let factoryCredit = validatedURL("https://thenounproject.com/browse/icons/term/factory/")
    static let shipCredit = validatedURL("https://thenounproject.com/browse/icons/term/ship/")
    static let attributionLicense = validatedURL("https://creativecommons.org/licenses/by/3.0/")

    static let messageHost = "ksharda.me"
    static let messagePath = "/unluckysevens/msg"

    private static func validatedURL(_ value: String) -> URL {
        guard let url = URL(string: value) else {
            preconditionFailure("Invalid application URL: \(value)")
        }
        return url
    }
}
