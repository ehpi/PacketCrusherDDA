import PacketCrusher
import Foundation
import Testing

@testable import PacketCrusherDDA

@Suite("Extractor Tests")
struct ExtractorTests {
    @Test("Naked stream")
    func nakedStream() async throws {
        let url = DataFile.science_2025_09_23.url

        let probe = DDANakedPacketProbe()
        var extractor = CarrierExtractor(with: DDANakedPacket.self)

        try extractor.extract(from: url, using: probe)

        let packets = await extractor.sink.collect()

        #expect(packets.count == 28)
    }

    @Test("Naked raw data stream")
    func nakedRawDataStream() async throws {
        let url = DataFile.science_2025_09_23.url

        let probe = DDANakedPacketProbe()
        var extractor = CarrierExtractor(with: DDANakedPacket.self)

        let instrument = DDAInstrument()
        var packetExtractor = PacketExtractorNext(instrument: instrument, from: extractor.sink)

        try extractor.extract(from: url, using: probe)
        try packetExtractor.extract()
        
        let packets = await packetExtractor.sink.collect()

        guard let first = packets.first else {
            Issue.record("Missing packets")
            return
        }

        guard case .rawData(let rawData) = try first.get().content else {
            Issue.record("Wrong packet kind")
            return
        }
        
        #expect(rawData.anodeData[0] == 3769)

        #expect(packets.count == 28)
        
        for (packet, eventNumber) in zip(packets, 0x0000_005b...) {
            guard case let .rawData(data) = try packet.get().content else {
                Issue.record("Wrong packet kind")
                return
            }
            
            guard case let .version0(header) = data.header.obligatory else {
                Issue.record("Wrong header version")
                return
            }
            
            #expect(header.eventNumber == eventNumber)
        }
    }
    
    @Test("Naked housekeeping stream")
    func nakedHousekeepingStream() async throws {
        let url = DataFile.hk_2025_09_23__14_03.url

        let probe = DDANakedPacketProbe(
            kind: .housekeeping,
            minTime: Date(timeIntervalSince1970: 1756677600),
            maxTime: Date(timeIntervalSince1970: 1759269600)
        )
        var extractor = CarrierExtractor(with: DDANakedPacket.self)

        let instrument = DDAInstrument()
        var packetExtractor = PacketExtractorNext(instrument: instrument, from: extractor.sink)

        try extractor.extract(from: url, using: probe)
        try packetExtractor.extract()
        
        let packets = await packetExtractor.sink.collect()

        var timestamp: UInt32 = 0
        
        for packet in packets {
            guard case let .housekeeping(content) = try packet.get().content else {
                Issue.record("Wrong packet kind")
                return
            }
            
            #expect(content.timestamp + 60 >= timestamp)
            timestamp = content.timestamp
        }
        
        
    }
}
