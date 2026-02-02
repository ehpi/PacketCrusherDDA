import PacketCrusher

public enum DDAPacketType: Sendable, Comparable, InstrumentPacketTypeNext {
    public var ccsdsAPID: UInt16? { nil }
    
    public init?(shortName: String) {
        switch shortName {
        case "Raw Data": self = .rawData
        case "housekeeping": self = .housekeeping
        case "unknown": self = .unknown
        default: return nil
        }
    }

    public var shortName: String {
        switch self {
        case .rawData: "Raw Data"
        case .housekeeping: "housekeeping"
        case .unknown: "unknown"
        }
    }

    public var ccsdsPacketID: UInt16? { nil }

    public var isScienceData: Bool {
        switch self {
        case .rawData: true
        default: false
        }
    }

    public var isCatalogData: Bool {
        false
    }

    public var isStatusData: Bool {
        switch self {
        case .housekeeping: true
        default: false
        }
    }

    public var isMemoryData: Bool { false }

    public var isLog: Bool { false }

    public var identifier: PacketTypeIdentifierNext {
        PacketTypeIdentifierNext(self.shortName)
    }

    public var compat: Compat<Self> {
        .init(inner: self)
    }

    case rawData
    case housekeeping
    case unknown
}
