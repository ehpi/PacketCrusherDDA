import ByteSized

public enum DDAFrameDescriptorVersion: Sendable, Equatable, Encodable {
    case version0
    case other(UInt8)

    var isUnknown: Bool {
        switch self {
        case .version0: false
        default: true
        }
    }
}

extension DDAFrameDescriptorVersion: FromBits {
    public static let defaultWidth = 2

    public init(
        reader: inout BitReader, data: inout some ByteSlice & ~Copyable, width: Int?,
        endianness: Endianness
    ) {
        var raw = reader.readBits(bits: 2, data: &data)
        let version = raw.readUInt8()

        self =
            switch version {
            case 0: .version0
            default: .other(version)
            }
    }
}

public enum DDAHeaderVersion: Sendable, Equatable, Encodable {
    case version0, version3
    case other(UInt8)

    var isUnknown: Bool {
        switch self {
        case .version0, .version3: false
        default: true
        }
    }
}

extension DDAHeaderVersion: FromBits {
    public static let defaultWidth = 2

    public init(
        reader: inout BitReader, data: inout some ByteSlice & ~Copyable, width: Int?,
        endianness: Endianness
    ) {
        var raw = reader.readBits(bits: 2, data: &data)
        let version = raw.readUInt8()

        self =
            switch version {
            case 0: .version0
            case 3: .version3
            default: .other(version)
            }
    }
}

public enum DDAFrameType: Sendable, Encodable {
    case rawData
    case simplifiedRawData
    case unknown(identifier: UInt8)

    var isUnknown: Bool {
        switch self {
        case .rawData, .simplifiedRawData: false
        default: true
        }
    }
}

extension DDAFrameType: FromBits {
    public static let defaultWidth = 5

    public init(
        reader: inout BitReader, data: inout some ByteSlice & ~Copyable, width: Int?,
        endianness: Endianness
    ) {
        var raw = reader.readBits(bits: 5, data: &data)
        let identifier = raw.readUInt8()

        self =
            switch identifier {
            case 1, 0: .rawData
            case 31: .simplifiedRawData
            default: .unknown(identifier: identifier)
            }
    }
}

public struct DDAChannel: Sendable, OptionSet, Encodable {
    public var rawValue: UInt8

    public init(rawValue: UInt8) {
        self.rawValue = rawValue
    }

    public static let channel1 = DDAChannel(rawValue: 1 << 0)
    public static let channel2 = DDAChannel(rawValue: 1 << 1)
    public static let channel3 = DDAChannel(rawValue: 1 << 2)
    public static let ts4 = DDAChannel(rawValue: 1 << 3)
    public static let qt = DDAChannel(rawValue: 1 << 4)
    public static let qir = DDAChannel(rawValue: 1 << 5)
    public static let qig = DDAChannel(rawValue: 1 << 6)
    public static let mp1 = DDAChannel(rawValue: 1 << 7)
    public static let mp2 = DDAChannel(rawValue: 1 << 8)
}

extension DDAChannel: FromBits {
    public static let defaultWidth = 9

    public init(
        reader: inout BitReader, data: inout some ByteSlice & ~Copyable, width: Int?,
        endianness: Endianness
    ) {
        var raw = reader.readBits(bits: 9, data: &data)
        let channels = raw.readUInt8()

        self.init(rawValue: channels)
    }
}

@Unpack(numBytes: 4)
public struct DDAFrameDescriptor: Sendable, Encodable {
    /// The version of the frame descriptor. If this increases we need to change this to an enum
    public let frameDescriptorVersion: DDAFrameDescriptorVersion
    /// The version of the obligatory header
    public let headerVersion: DDAHeaderVersion
    /// ???
    public let rp: Bool
    /// ???
    public let rl: Bool
    /// ???
    public let c: Bool
    /// Flight software version
    @Packed(.width(bits: 3))
    public let fsw: UInt8
    /// The frame type
    public let frameType: DDAFrameType
    /// ???
    @Packed(.width(bits: 3))
    public let ipeVersion: UInt8
    /// ???
    public let s: Bool
    /// Channels
    public let channels: DDAChannel
    /// Hardware unit?
    @Packed(.width(bits: 2))
    public let hardwareUnit: UInt8
    /// ???
    public let rb: Bool
    /// Optional Header?
    public let oh: Bool
}
