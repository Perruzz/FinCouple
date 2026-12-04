import Foundation
import Security

/// Snapshot leggero condiviso tra l'app Flutter (`Runner`) e l'estensione
/// WidgetKit (`FinCoupleWidget`) tramite Keychain access group wildcard del
/// team (funziona anche con Apple ID gratuito / Personal Team, senza App Groups).
struct WidgetSnapshot: Codable {
  let safeTodayText: String
  let safeMonthText: String
  let safeRatio: Double
  let statusTone: String
  let coupleStatusLabel: String
  let coupleStatusAmount: String
  let jointLabel: String
  let jointAmount: String
  let paletteName: String
  let privacyMasked: Bool
  let titleToday: String
  let titleMonth: String
  let quickAddLabel: String
  let updatedAt: String

  static let placeholder = WidgetSnapshot(
    safeTodayText: "€ 42",
    safeMonthText: "€ 680",
    safeRatio: 0.72,
    statusTone: "ok",
    coupleStatusLabel: "Coppia in pari",
    coupleStatusAmount: "€ 0,00",
    jointLabel: "Conto Casa",
    jointAmount: "€ 2.450",
    paletteName: "matchaSage",
    privacyMasked: false,
    titleToday: "Puoi spendere oggi",
    titleMonth: "Nel mese",
    quickAddLabel: "Spesa",
    updatedAt: ""
  )
}

enum WidgetSharedStore {
  private static let service = "com.perruzz.fincouple.widget"
  private static let account = "snapshot_v1"
  private static let fallbackDefaultsKey = "fincouple.widget.snapshot_v1"

  private static var accessGroup: String? {
    guard
      let prefix = Bundle.main.object(forInfoDictionaryKey: "AppIdentifierPrefix") as? String,
      !prefix.isEmpty,
      !prefix.contains("$(")
    else {
      return nil
    }
    return "\(prefix)com.perruzz.fincouple.widget"
  }

  static func save(_ snapshot: WidgetSnapshot) {
    guard let data = try? JSONEncoder().encode(snapshot) else { return }
    // Salva sempre anche in UserDefaults come fallback per simulatore/debug.
    UserDefaults.standard.set(data, forKey: fallbackDefaultsKey)

    var query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    if let group = accessGroup {
      query[kSecAttrAccessGroup as String] = group
    }
    SecItemDelete(query as CFDictionary)

    var item = query
    item[kSecValueData as String] = data
    item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
    let status = SecItemAdd(item as CFDictionary, nil)
    if status != errSecSuccess && accessGroup != nil {
      // Fallback senza access group su simulatore senza profilo firmato.
      var localItem: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccount as String: account,
        kSecValueData as String: data,
        kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
      ]
      SecItemDelete([
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccount as String: account,
      ] as CFDictionary)
      SecItemAdd(localItem as CFDictionary, nil)
    }
  }

  static func load() -> WidgetSnapshot? {
    var query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecReturnData as String: true,
      kSecMatchLimit as String: kSecMatchLimitOne,
    ]
    if let group = accessGroup {
      query[kSecAttrAccessGroup as String] = group
    }
    var result: AnyObject?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status == errSecSuccess, let data = result as? Data,
       let decoded = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    {
      return decoded
    }
    if accessGroup != nil {
      query.removeValue(forKey: kSecAttrAccessGroup as String)
      var fallbackResult: AnyObject?
      if SecItemCopyMatching(query as CFDictionary, &fallbackResult) == errSecSuccess,
         let data = fallbackResult as? Data,
         let decoded = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
      {
        return decoded
      }
    }
    if let data = UserDefaults.standard.data(forKey: fallbackDefaultsKey),
       let decoded = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    {
      return decoded
    }
    return nil
  }

  static func clear() {
    UserDefaults.standard.removeObject(forKey: fallbackDefaultsKey)
    var query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    if let group = accessGroup {
      query[kSecAttrAccessGroup as String] = group
      SecItemDelete(query as CFDictionary)
      query.removeValue(forKey: kSecAttrAccessGroup as String)
    }
    SecItemDelete(query as CFDictionary)
  }
}
