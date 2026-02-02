import PacketCrusher

public enum DDAFSW: InstrumentFSWNext {

    public typealias InstrumentType = DDAInstrument

    case version1

    public var name: String {
        switch self {
        case .version1: "Version 1"
        }
    }

    public var raw: Int {
        switch self {
        case .version1: 1
        }
    }

    public var xmlSubDirectory: String? { nil }

    public init?(rawValue: Int) {
        switch rawValue {
        case 1: self = .version1
        default: return nil
        }
    }

    public init(name: String) throws(PacketCrusherError) {
        switch name {
        case "Version 1": self = .version1
        default: throw .unsupportedFSW(.dda, name)
        }
    }

    public static var latest: DDAFSW { .version1 }

    public var description: String {
        self.name
    }

}
