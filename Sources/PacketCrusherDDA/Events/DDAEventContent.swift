import Foundation
import InstrumentValue
import PacketCrusher

public struct DDAEventContent: Sendable, InstrumentEventContentNext {
    public var uuid: UUID

    public var eventNumber: Int

    public var eventCount: Int

    public var eventTime: Int

    public var instrumentValues: [InstrumentValue]

    public var packetIDs: [UUID]

    public var waveform: PacketCrusher.EventWaveform

    public var auxiliaryWaveforms: [PacketCrusher.EventWaveform]

    public var compat: Compat<Self> {
        .init(inner: self)
    }

    public init(rawData: DDARawDataFrame, packetID: UUID) {
        self.uuid = UUID()
        self.eventNumber = rawData.header.eventNumber.map { Int($0) } ?? -1
        self.eventCount = Int(1)
        self.eventTime = rawData.header.eventTime.map { Int($0) } ?? -1
        self.instrumentValues = []
        self.packetIDs = [packetID]
        self.waveform = EventWaveform(
            amplitudes: rawData.anodeData, maximumDNvalue: 0x0FFF, startTime: 0,
            samplingTime: 1 / Double(DDAPacket.sampleRate), isInverted: true,
            compressionFactor: 1.0)
        self.auxiliaryWaveforms = [
            EventWaveform(
                amplitudes: rawData.dynodeData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.sampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.ionGridData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.ionRingData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.impactTarget, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.trajectorySensorAData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.trajectorySensorBData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.trajectorySensorBData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
            EventWaveform(
                amplitudes: rawData.trajectorySensorDData, maximumDNvalue: 0x0FFF, startTime: 0,
                samplingTime: 1 / Double(DDAPacket.auxiliarySampleRate), compressionFactor: 1.0),
        ]
    }
}

extension DDAEventContent: InstrumentEventContent {
    public var instrument: PacketCrusher.InstrumentType {
        .dda
    }
}

extension DDAEventContent: InstrumentEntity {
    public struct Fragment: InstrumentEntityFragment {
        public typealias Id = UUID

        public let entityId: UUID
        let frame: DDARawDataFrame
    }

    public typealias InstrumentType = DDAInstrument

    public init(fragments: consuming [Fragment]) throws(PacketCrusherError) {
        guard let first = fragments.first else {
            throw .invalidEventContent
        }

        self.init(rawData: first.frame, packetID: first.entityId)
    }

    public static func isComplete(collection: borrowing [Fragment]) throws(PacketCrusher
        .PacketCrusherError) -> Bool
    {
        collection.count == 1
    }

    public static func extractFragments(from packet: DDAPacket) throws(PacketCrusher
        .PacketCrusherError) -> [Fragment]
    {
        switch packet.content {
        case .rawData(let rawData): [.init(entityId: packet.uuid, frame: rawData)]
        default: []
        }
    }
}
