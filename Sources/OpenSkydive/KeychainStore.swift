// Adapted from UllrAI/SayKuku (Apache-2.0) for OpenSkydive.
import Foundation
import Security

struct KeychainStore: Sendable {
    let service: String
    private let account = "openrouter"

    init(service: String = (Bundle.main.bundleIdentifier ?? "run.openskydive.dev") + ".secure-storage") {
        self.service = service
    }

    func read() throws -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw Self.failure }
        guard let data = item as? Data, let value = String(data: data, encoding: .utf8) else {
            throw Self.failure
        }
        return value
    }

    func set(_ value: String) throws {
        let data = Data(value.utf8)
        let query = baseQuery
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var item = query
            item[kSecValueData as String] = data
            item[kSecAttrLabel as String] = "OpenSkydive"
            let addStatus = SecItemAdd(item as CFDictionary, nil)
            if addStatus == errSecDuplicateItem {
                let retryStatus = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
                guard retryStatus == errSecSuccess else { throw Self.failure }
            } else if addStatus != errSecSuccess {
                throw Self.failure
            }
        } else if status != errSecSuccess {
            throw Self.failure
        }
    }

    func remove() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw Self.failure }
    }

    private static var failure: Problem {
        Problem(t("Check access to your login keychain.", "请检查登录钥匙串的访问权限。"))
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
}
