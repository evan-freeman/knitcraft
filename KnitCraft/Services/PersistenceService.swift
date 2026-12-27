import Foundation

protocol StorePersistence: Sendable {
    func load() throws -> AppSnapshot?
    func save(_ snapshot: AppSnapshot) throws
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
                .appendingPathComponent("knitcraft_store.json")
        }
    }

    func load() throws -> AppSnapshot? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(AppSnapshot.self, from: data)
    }

    func save(_ snapshot: AppSnapshot) throws {
        let directory = fileURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(snapshot)
        try data.write(to: fileURL, options: [.atomic])
    }
}

final class InMemoryPersistence: StorePersistence, @unchecked Sendable {
    private let lock = NSLock()
    private var snapshot: AppSnapshot?

    init(initialSnapshot: AppSnapshot? = nil) {
        self.snapshot = initialSnapshot
    }

    func load() throws -> AppSnapshot? {
        lock.lock()
        defer { lock.unlock() }
        return snapshot
    }

    func save(_ snapshot: AppSnapshot) throws {
        lock.lock()
        defer { lock.unlock() }
        self.snapshot = snapshot
    }
}
