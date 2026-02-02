import ByteSized
import Foundation
import PacketCrusher

public struct DDANakedPacket: Sendable, Encodable {
    public let kind: DDANakedPacketProbe.PacketKind

    public let payload: Arc<Bytes>
}

public struct DDANakedPacketProbe: PacketProbe {
    public enum Seed: Sendable {
        case rawData(descriptor: DDAFrameDescriptor)
        case housekeeping(timestamp: UInt32)
    }
    
    public enum PacketKind: Sendable, Encodable {
        case rawData, housekeeping
    }
    
    public var contextWindow: Int {
        switch self.kind {
        case .rawData: 8
        case .housekeeping: 4
        }
    }

    public let minTime: Date
    public let maxTime: Date
    public let kind: PacketKind
    
    public init(kind: PacketKind = .rawData, minTime: Date = Date(timeIntervalSince1970: 1577833200.0), maxTime: Date = Date()) {
        self.kind = kind
        self.minTime = minTime
        self.maxTime = maxTime
    }
    
    public func isRawData(window: inout some ByteSlice & ~Copyable) -> ProbeResponse<Seed> {
       if window.getUInt64(at: 0) == 0 {
            return .advance
        }
        var reader = BitReader()
        let descriptor = DDAFrameDescriptor(
            reader: &reader,
            data: &window,
            width: nil,
            endianness: .big
        )
        if descriptor.frameDescriptorVersion.isUnknown
            || descriptor.headerVersion.isUnknown
            || descriptor.fsw == 0
        {
            return .advance
        }
        let timestamp = UInt32(reader: &reader, data: &window, width: nil, endianness: .big)
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))

        if date < self.minTime || date > self.maxTime {
            return .advance
        }

        return switch descriptor.headerVersion {
        case .version3:
            .candidate(length: 14819 * 4, seed: .rawData(descriptor: descriptor))
        case .version0:
            .candidate(length: 14825 * 4, seed: .rawData(descriptor: descriptor))
        default:
            .advance
        } 
    }
    
    public func isHousekeeping(window: inout some ByteSlice & ~Copyable) -> ProbeResponse<Seed> {
        let timestamp = window.readUInt32()
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        
        if date >= self.minTime && date <= self.maxTime {
            return .candidate(length: 144, seed: .housekeeping(timestamp: timestamp))
        } else {
            return .advance
        }
    }
    
    public func isCandidate(window: inout some ByteSlice & ~Copyable) -> ProbeResponse<
        Seed
    > {
        switch self.kind {
        case .rawData: self.isRawData(window: &window)
        case .housekeeping: self.isHousekeeping(window: &window)
        }
    }

    public func validate(data: borrowing some ByteSlice & ~Copyable, seed: Seed)
        -> Bool
    {
        true
    }
}

// Implementation for naked packets
extension DDANakedPacket: CarrierPacket {
    public typealias Probe = DDANakedPacketProbe
    public typealias InstrumentType = DDAInstrument

    public var ccsdsHeader: CCSDSHeader? { nil }
    
    public var packetType: DDAPacketType {
        switch self.kind {
        case .rawData: .rawData
        case .housekeeping: .housekeeping
        }
    }
    
    public init(bytes: consuming ByteSized.Bytes, seed: DDANakedPacketProbe.Seed)
        throws(PacketCrusher.PacketRejection)
    {
        self.payload = Arc(value: bytes)
        
        switch seed {
        case .rawData(descriptor: _):
            self.kind = .rawData
            var copy = self.payload.value.shared()
            let header = DDAHeader(data: &copy)
            
            if case .version0(_) = header.obligatory {
                // TODO: checksum. What is it? CRC? Other?
                
                /* if computed != obligatory.headerChecksum {
                 throw .init(
                 reason:
                 "Invalid header checksum: expected \(obligatory.headerChecksum) but got \(computed)"
                 )
                 } */
            }
        case .housekeeping(timestamp: _):
            self.kind = .housekeeping
        }
    }
}
