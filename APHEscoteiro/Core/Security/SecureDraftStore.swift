import Foundation
import CryptoKit

/// Rascunho local cifrado (AES-GCM, chave no Keychain, arquivo com proteção completa).
/// Usado para não perder um atendimento preenchido quando a conexão falha.
final class SecureDraftStore {
    private let keychain = Keychain(service: "br.org.aphescoteiro.drafts")
    private let keyAccount = "draft-key"
    private let fileURL: URL

    init(fileName: String = "occurrence-draft.bin") {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent(fileName)
    }

    var hasDraft: Bool { FileManager.default.fileExists(atPath: fileURL.path) }

    func save<T: Encodable>(_ value: T) throws {
        let data = try JSONCoding.encoder.encode(value)
        let sealed = try AES.GCM.seal(data, using: encryptionKey())
        guard let combined = sealed.combined else { return }
        try combined.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    func load<T: Decodable>(_ type: T.Type) -> T? {
        guard let combined = try? Data(contentsOf: fileURL),
              let box = try? AES.GCM.SealedBox(combined: combined),
              let symmetricKey = try? encryptionKey(),
              let data = try? AES.GCM.open(box, using: symmetricKey)
        else { return nil }
        return try? JSONCoding.decoder.decode(T.self, from: data)
    }

    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func encryptionKey() throws -> SymmetricKey {
        if let data = keychain.data(for: keyAccount) { return SymmetricKey(data: data) }
        let newKey = SymmetricKey(size: .bits256)
        try keychain.set(newKey.withUnsafeBytes { Data($0) }, for: keyAccount)
        return newKey
    }
}
