import PacketCrusher

extension Compat<DDAPacketType>: CaseIterable {

}

extension Compat<DDAPacketType>: PacketType {
    public init?(shortName: String) {
        guard let inner = DDAPacketType(shortName: shortName) else { return nil }
        self.inner = inner
    }

    init(inner: DDAPacketType) {
        self.inner = inner
    }

    public var shortName: String { self.inner.shortName }

    public var ccsdsPacketID: UInt16 { self.inner.ccsdsPacketID ?? 0 }

    public var isScienceData: Bool { self.inner.isScienceData }

    public var isCatalogData: Bool { self.inner.isCatalogData }

    public var isStatusData: Bool { self.inner.isStatusData }

    public var isMemoryData: Bool { self.inner.isMemoryData }

    public var isLog: Bool { self.inner.isLog }

    public var identifier: PacketCrusher.PacketTypeIdentifier { .init(self.shortName) }

    public static var allCases: [Self] {
        DDAPacketType.allCases.map { .init(inner: $0) }
    }
}
