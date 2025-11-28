//
//  KeyChainService.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import Foundation
import Security

final class KeyChainService {
    
    static let shared = KeyChainService()
    private init() { }
    
    func saveArrayToKeychain<T: Codable>(_ array: [T], key: String) {
        do {
            let data = try JSONEncoder().encode(array)
            
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrAccount as String: key,
                kSecValueData as String: data
            ]
            SecItemDelete(query as CFDictionary)
            
            let status = SecItemAdd(query as CFDictionary, nil)
            if status != errSecSuccess {
                print("Failed to save array to Keychain, status:", status)
            }
            
        } catch {
            print("Encoding error:", error)
        }
    }
    
    func loadArrayFromKeychain<T: Codable>(key: String, type: T.Type) -> [T]? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess, let data = result as? Data else {
            print("Keychain load failed, status:", status)
            return nil
        }
        
        do {
            return try JSONDecoder().decode([T].self, from: data)
        } catch {
            print("Decoding error:", error)
            return nil
        }
    }
}

