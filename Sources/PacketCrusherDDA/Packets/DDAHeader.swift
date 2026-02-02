import ByteSized
import PacketCrusher

@Unpack(numBytes: 6)
public struct HighVoltageParameters: Sendable, Encodable {
    @Packed(.width(bits: 12))
    public let m: UInt16

    @Packed(.width(bits: 12))
    public let target: UInt16

    @Packed(.width(bits: 12))
    public let reflectron: UInt16

    @Packed(.width(bits: 12))
    public let s: UInt16
}

@Unpack(numBytes: 8)
public struct Quaternion: Sendable, Encodable {
    public let x: UInt16
    public let y: UInt16
    public let z: UInt16
    public let w: UInt16
}

@Unpack(numBytes: 12)
public struct DDAHeaderVersion3: Sendable, Encodable {
    public let eventTime: UInt32
    public let eventNumber: UInt32

    public let triggerMask: DDAChannel
    @Packed(.width(bits: 3))
    public let eventClass: UInt8

    public let highVoltageParameters: HighVoltageParameters
}

@Unpack(numBytes: 36)
public struct DDAHeaderVersion0: Sendable, Encodable {
    public let eventTime: UInt32
    public let eventNumber: UInt32

    public let orientation: Quaternion

    public let triggerMask: DDAChannel
    @Packed(.width(bits: 3))
    public let eventClass: UInt8

    public let highVoltageParameters: HighVoltageParameters

    @Packed(.skip(bits: 68))
    public let headerChecksum: UInt16
    public let optionalHeaderChecksum: UInt16
}

public struct DDAHeader: Sendable, Encodable {
    public enum Version: Sendable, Encodable {
        case version0(DDAHeaderVersion0)
        case version3(DDAHeaderVersion3)
        case unknown
        
        public var eventTime: UInt32? {
            switch self {
            case let .version0(version0): version0.eventTime
            case let .version3(version3): version3.eventTime
            default: nil
            }
        }
        
        public var eventNumber: UInt32? {
            switch self {
            case let .version0(version0): version0.eventNumber
            case let .version3(version3): version3.eventNumber
            default: nil
            }
        }
    }

    public let frameDescriptor: DDAFrameDescriptor
    public let obligatory: Version
    public let obligatoryBytes: Arc<Bytes>

    public var eventNumber: UInt32? {
        switch self.obligatory {
        case .version0(let version0): version0.eventNumber
        case .version3(let version3): version3.eventNumber
        default: nil
        }
    }

    public var eventTime: UInt32? {
        switch self.obligatory {
        case .version0(let version0): version0.eventTime
        case .version3(let version3): version3.eventTime
        default: nil
        }
    }

    public var highVoltageParameters: HighVoltageParameters? {
        switch self.obligatory {
        case .version0(let version0): version0.highVoltageParameters
        case .version3(let version3): version3.highVoltageParameters
        default: nil
        }
    }

    public init(data: inout Bytes) {
        var reader = BitReader()
        self.frameDescriptor = DDAFrameDescriptor(
            reader: &reader, data: &data, width: nil, endianness: .big
        )

        switch self.frameDescriptor.headerVersion {
        case .version0:
            self.obligatoryBytes = Arc(value: data.getSlice(at: data.readerIndex, length: 36))
            self.obligatory = .version0(
                DDAHeaderVersion0(
                    reader: &reader, data: &data, width: nil, endianness: .big
                )
            )
        case .version3:
            self.obligatoryBytes = Arc(value: data.getSlice(at: data.readerIndex, length: 12))
            self.obligatory = .version3(
                DDAHeaderVersion3(
                    reader: &reader, data: &data, width: nil, endianness: .big
                )
            )
        default:
            self.obligatoryBytes = Arc(value: data.getSlice(at: data.readerIndex, length: 0))
            self.obligatory = .unknown
        }

    }
}
