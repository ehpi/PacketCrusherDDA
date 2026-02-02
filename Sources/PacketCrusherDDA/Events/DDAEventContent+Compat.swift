import Foundation
import PacketCrusher

extension Compat<DDAEventContent>: InstrumentEventContent {
    public var instrument: PacketCrusher.InstrumentType {
        .dda
    }

    public var uuid: UUID {
        self.inner.uuid
    }

    public var eventCount: Int {
        self.inner.eventCount
    }
}
