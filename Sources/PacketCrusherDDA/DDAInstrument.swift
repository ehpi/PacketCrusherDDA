import Foundation
import PacketCrusher

public struct DDAInstrument: Instrument {
    public var fsw: DDAFSW

    public typealias Packet = DDAPacket
    public typealias FSW = DDAFSW
    public typealias AdcChannel = DDAAdcChannel
    public typealias EventContent = DDAEventContent

    public static let name = "dda"
    public static let displayName = "DDA"

    public var xmlRoot: URL? { nil }

    public init(fsw: DDAFSW? = nil) {
        self.fsw = fsw ?? .latest
    }
}
