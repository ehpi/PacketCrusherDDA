import Foundation

enum DataFile {
    case science_2025_09_23
    case hk_2025_09_23__14_03
    case hk_2025_09_23__16_26

    var file: String {
        switch self {
        case .science_2025_09_23: "aa_science_20250923_170829_as_received"
        case .hk_2025_09_23__14_03: "aa_hk_20250923_140353_as_received"
        case .hk_2025_09_23__16_26: "aa_hk_20250923_162639_as_received"
        }
    }

    var url: URL {
        let ccsds = getURL(to: file)
        guard FileManager.default.fileExists(atPath: ccsds.path)
        else { fatalError("Data input file \(file) does not exist.") }
        return ccsds
    }

    private func getURL(to file: String) -> URL {
        if let url = Bundle.module.url(
            forResource: file,
            withExtension: "tlm",
            subdirectory: "Resources"
        ) {
            return url
        } else if let url = Bundle.module.url(
            forResource: file,
            withExtension: nil,
            subdirectory: "Resources"
        ) {
            return url
        } else {
            fatalError("Could not locate the data file")
        }
    }
}
