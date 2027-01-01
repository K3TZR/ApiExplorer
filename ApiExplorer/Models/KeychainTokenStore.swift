import Foundation
import Security

protocol SmartlinkTokenStore: Sendable {
  func read() async throws -> String?
  func write(_ token: String?) async throws
}

actor KeychainTokenStore: SmartlinkTokenStore {
  private let service = (Bundle.main.bundleIdentifier ?? "ApiExplorer") + ".smartlink"
  private let account = "refreshToken"

  private var query: [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
  }

  func read() throws -> String? {
    var request = query
    request[kSecReturnData as String] = true
    request[kSecMatchLimit as String] = kSecMatchLimitOne
    var result: CFTypeRef?
    let status = SecItemCopyMatching(request as CFDictionary, &result)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess else { throw KeychainError(status: status) }
    guard let data = result as? Data, let token = String(data: data, encoding: .utf8) else {
      throw KeychainError(status: errSecDecode)
    }
    return token
  }

  func write(_ token: String?) throws {
    guard let token else {
      let status = SecItemDelete(query as CFDictionary)
      guard status == errSecSuccess || status == errSecItemNotFound else {
        throw KeychainError(status: status)
      }
      return
    }

    let data = Data(token.utf8)
    let attributes = [kSecValueData as String: data]
    let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
    if status == errSecItemNotFound {
      var item = query
      item[kSecValueData as String] = data
      item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
      let addStatus = SecItemAdd(item as CFDictionary, nil)
      if addStatus == errSecDuplicateItem {
        let retryStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        guard retryStatus == errSecSuccess else { throw KeychainError(status: retryStatus) }
      } else if addStatus != errSecSuccess {
        throw KeychainError(status: addStatus)
      }
    } else if status != errSecSuccess {
      throw KeychainError(status: status)
    }
  }

  private struct KeychainError: LocalizedError {
    let status: OSStatus
    var errorDescription: String? { "Keychain error \(status)" }
  }
}

