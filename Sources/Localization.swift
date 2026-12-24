import Foundation

func localized(_ key: String) -> String {
    Bundle.main.localizedString(forKey: key, value: nil, table: nil)
}

var licenseText: String {
    let files = ["CREDITS", "LICENSE"]
    return files.map { name in
        Bundle.main.url(forResource: name, withExtension: "txt")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) }
            ?? localized("Credits unavailable")
    }.joined(separator: "\n\n")
}
