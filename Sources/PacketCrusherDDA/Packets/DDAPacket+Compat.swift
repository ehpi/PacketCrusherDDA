import Foundation
import PacketCrusher
import Snowflake

extension Compat<DDAPacket>: Identifiable {}

extension Compat<DDAPacket>: CustomStringConvertible {}

extension Compat<DDAPacket>: Encodable {
    public func encode(to encoder: any Encoder) throws {
        try self.inner.encode(to: encoder)
    }
}

extension Compat<DDAPacket>: Packet {
    public var snowflake: Snowflake {
        fatalError()
    }
    
    public var uuid: UUID {
        self.inner.uuid
    }

    public var instrument: PacketCrusher.InstrumentType { .dda }

    public var apid: Int {
        get { (self.inner.carrier.ccsdsHeader?.apid).map { Int($0) } ?? -1 }
        set {}
    }

    public var sequenceFlag: PacketCrusher.CCSDSSequenceFlag {
        get { self.inner.carrier.ccsdsHeader?.sequenceFlags ?? .unsegmented }
        set {}
    }

    public var sequenceCount: Int {
        get { (self.inner.carrier.ccsdsHeader?.sequenceCount).map { Int($0) } ?? -1 }
        set {}
    }

    public var length: Int {
        get { self.inner.carrier.payload.value.readableBytes }
        set {}
    }

    public var data: Data {
        get { self.inner.carrier.payload.value.data() }
        set {}
    }

    public var rawData: Data {
        self.data
    }

    public var isScienceData: Bool {
        self.inner.type.isScienceData
    }

    public var isCatalogData: Bool {
        self.inner.type.isCatalogData
    }

    public var isStatusData: Bool {
        self.inner.type.isStatusData
    }

    public var isMemoryData: Bool {
        self.inner.type.isMemoryData
    }

    public var isLog: Bool {
        self.inner.type.isLog
    }

    public var packetGenerationTime: Double {
        get { 0.0 }
        set {}
    }

    public var packetGenerationTimeSeconds: UInt32 {
        get { 0 }
        set {}
    }

    public var packetGenerationTimeSubSeconds: UInt16 {
        get { 0 }
        set {}
    }

    public var packetGenerationTimeString: String {
        get { "" }
        set {}
    }

    public var packetCount: Int {
        get { 0 }
        set {}
    }

    public init(inner: DDAPacket) {
        self.inner = inner
    }

    public init(from ccsds: PacketCrusher.CCSDS) throws {
        fatalError("Not supported")
    }
    
    public init(uuid: UUID, snowflakeID: Snowflake.RawValue?, sequenceFlag: PacketCrusher.CCSDSSequenceFlag, sequenceCount: Int, length: Int, data: Data, packetGenerationTime: TimeInterval?, packetGenerationTimeSeconds: UInt32, packetGenerationTimeSubSeconds: UInt16, packetCount: Int) throws {
        fatalError()
    }
    
    public static func createPacket(with apid: Int, uuid: UUID, snowflakeID: Snowflake.RawValue?, sequenceFlag: PacketCrusher.CCSDSSequenceFlag, sequenceCount: Int, length: Int, data: Data, packetGenerationTimeSeconds: UInt32, packetGenerationTimeSubSeconds: UInt16, packetCount: Int) throws -> any PacketCrusher.Packet {
        fatalError()
    }
    
    public static func createPacket(with apid: Int, uuid: UUID, snowflakeID: Snowflake.RawValue?, sequenceFlag: PacketCrusher.CCSDSSequenceFlag, sequenceCount: Int, length: Int, data: Data, packetGenerationTime: TimeInterval, packetCount: Int) throws -> any PacketCrusher.Packet {
        fatalError()
    }
}
