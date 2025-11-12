import Foundation
import SwiftUI

class APIKeyManager: ObservableObject {
    @Published var proPublicaKey: String {
        didSet {
            saveKey(key: proPublicaKey, for: "ProPublica")
        }
    }

    @Published var openSecretsKey: String {
        didSet {
            saveKey(key: openSecretsKey, for: "OpenSecrets")
        }
    }

    @Published var claudeKey: String {
        didSet {
            saveKey(key: claudeKey, for: "Claude")
        }
    }

    var areKeysConfigured: Bool {
        !proPublicaKey.isEmpty && !claudeKey.isEmpty
    }

    init() {
        self.proPublicaKey = APIKeyManager.loadKey(for: "ProPublica") ?? ""
        self.openSecretsKey = APIKeyManager.loadKey(for: "OpenSecrets") ?? ""
        self.claudeKey = APIKeyManager.loadKey(for: "Claude") ?? ""
    }

    // MARK: - Keychain Storage

    private func saveKey(key: String, for service: String) {
        if key.isEmpty {
            deleteKey(for: service)
            return
        }

        let keychainQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "PoliticianFactCheck",
            kSecValueData as String: key.data(using: .utf8)!
        ]

        // Delete any existing item
        SecItemDelete(keychainQuery as CFDictionary)

        // Add new item
        let status = SecItemAdd(keychainQuery as CFDictionary, nil)
        if status != errSecSuccess {
            print("Error saving \(service) key: \(status)")
        }
    }

    private static func loadKey(for service: String) -> String? {
        let keychainQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "PoliticianFactCheck",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(keychainQuery as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let key = String(data: data, encoding: .utf8) else {
            return nil
        }

        return key
    }

    private func deleteKey(for service: String) {
        let keychainQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "PoliticianFactCheck"
        ]

        SecItemDelete(keychainQuery as CFDictionary)
    }

    func clearAllKeys() {
        proPublicaKey = ""
        openSecretsKey = ""
        claudeKey = ""
    }
}
