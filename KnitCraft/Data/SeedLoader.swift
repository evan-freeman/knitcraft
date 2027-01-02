import Foundation

enum SeedLoader {
    static let bundle: SeedBundle = loadSeedBundle()

    static func loadSeedBundle(from bundle: Bundle = .main) -> SeedBundle {
        guard let url = bundle.url(forResource: "seed-data", withExtension: "json") else {
            fatalError("Missing bundled shared/seed-data.json resource.")
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(SeedBundle.self, from: data)
        } catch {
            fatalError("Failed to decode seed-data.json: \(error)")
        }
    }
}
