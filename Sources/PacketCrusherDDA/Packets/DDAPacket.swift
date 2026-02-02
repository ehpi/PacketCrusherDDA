import ByteSized
import Foundation
import PacketCrusher

public struct DDAPacket: InstrumentPacket, Encodable {
    public typealias PacketType = DDAPacketType

    private enum CodingKeys: String, CodingKey {
        case carrier, header, content
    }

    public enum Content: Sendable, Encodable {
        case unresolved(Arc<Bytes>)
        case rawData(DDARawDataFrame)
        case housekeeping(DDAHousekeepingFrame)
    }

    public typealias InstrumentType = DDAInstrument

    public static let sampleRate: Int = 350_000_000
    public static let auxiliarySampleRate: Int = 40_000_000

    public let carrier: any CarrierPacket
    public let content: Content
    public let instrument: DDAInstrument
    public let uuid = UUID()

    public var type: DDAPacketType {
        switch content {
        case .rawData(_): .rawData
        case .housekeeping(_): .housekeeping
        case .unresolved(_): .unknown
        }
    }

    public var data: Data {
        self.carrier.payload.value.data()
    }

    public var length: Int {
        self.carrier.payload.value.readableBytes
    }

    public var packetCount: Int {
        0
    }

    public var compat: Compat<Self> {
        .init(inner: self)
    }

    public var eventNumber: Int? {
        switch self.content {
        case .rawData(let rawData): rawData.header.eventNumber.map { Int($0) }
        default: nil
        }
    }

    public static func resolve<C: CarrierPacket<DDAInstrument>>(
        carrier: C,
        using: borrowing DDAInstrument
    ) throws(PacketCrusherError) -> DDAPacket {
        let content: DDAPacket.Content
        switch carrier.packetType {
        case .rawData:
            content = .rawData(.init(carrier: carrier))
        case .housekeeping:
            content = .housekeeping(.init(carrier: carrier))
        default:
            content = .unresolved(carrier.payload)
        }

        return .init(carrier: carrier, content: content, instrument: using)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(content, forKey: .content)

        try self.carrier.encode(to: container.superEncoder(forKey: .carrier))
    }
}
