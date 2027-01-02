import Foundation
import Synchronization

protocol StorePersistence: Sendable {
    func load() throws -> AppSnapshot?
    func save(_ snapshot: AppSnapshot) throws
}

enum SnapshotCodec {
    static func encode(_ snapshot: AppSnapshot) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(snapshot)
    }

    static func encodeString(_ snapshot: AppSnapshot) throws -> String {
        let data = try encode(snapshot)
        guard let text = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileWriteInapplicableStringEncoding)
        }
        return text
    }

    static func decode(from data: Data) throws -> AppSnapshot {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let snapshot = try decoder.decode(AppSnapshot.self, from: data)
        guard snapshot.schemaVersion == AppSnapshot.currentSchemaVersion else {
            throw PersistenceError.unsupportedSchemaVersion(snapshot.schemaVersion)
        }
        return snapshot
    }

    static func decode(from string: String) throws -> AppSnapshot {
        guard let data = string.data(using: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return try decode(from: data)
    }
}

enum PersistenceError: LocalizedError, Sendable {
    case unsupportedSchemaVersion(Int)

    var errorDescription: String? {
        switch self {
        case .unsupportedSchemaVersion(let version):
            return "Backup uses schema version \(version); expected version \(AppSnapshot.currentSchemaVersion)."
        }
    }
}

final class JSONFilePersistence: StorePersistence, Sendable {
    let fileURL: URL

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            self.fileURL = support
                .appendingPathComponent("KnitCraft", isDirectory: true)
                .appendingPathComponent("knitcraft_store_v2.json")
        }
    }

    func load() throws -> AppSnapshot? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        let data = try Data(contentsOf: fileURL)
        return try SnapshotCodec.decode(from: data)
    }

    func save(_ snapshot: AppSnapshot) throws {
        let directory = fileURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        let data = try SnapshotCodec.encode(snapshot)
        try data.write(to: fileURL, options: [.atomic])
    }
}

final class InMemoryPersistence: StorePersistence, Sendable {
    private let storage: Mutex<AppSnapshot?>

    init(initialSnapshot: AppSnapshot? = nil) {
        self.storage = Mutex(initialSnapshot)
    }

    func load() throws -> AppSnapshot? {
        storage.withLock { $0 }
    }

    func save(_ snapshot: AppSnapshot) throws {
        storage.withLock { $0 = snapshot }
    }
}
