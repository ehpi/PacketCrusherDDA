import ByteSized
import PacketCrusher

public struct DDARawDataFrame: Sendable, Encodable {
    public let header: DDAHeader

    public let anodeData: [UInt16]
    public let dynodeData: [UInt16]
    public let ionGridData: [UInt16]
    public let ionRingData: [UInt16]
    public let impactTarget: [UInt16]
    public let trajectorySensorDData: [UInt16]
    public let trajectorySensorCData: [UInt16]
    public let trajectorySensorBData: [UInt16]
    public let trajectorySensorAData: [UInt16]

    public init<C: CarrierPacket>(carrier: C) {
        var data = carrier.payload.value.shared()
        self.header = DDAHeader(data: &data)
        
        var slice = data.readSlice(length: 4 * 3282)
        self.anodeData = PackedArray(from: &slice, length: 8750).data
        slice = data.readSlice(length: 4 * 3282)
        self.dynodeData = PackedArray(from: &slice, length: 8750).data

        slice = data.readSlice(length: 4 * 750)
        self.ionGridData = PackedArray(from: &slice, length: 2000).data
        slice = data.readSlice(length: 4 * 750)
        self.ionRingData = PackedArray(from: &slice, length: 2000).data
        slice = data.readSlice(length: 4 * 750)
        self.impactTarget = PackedArray(from: &slice, length: 2000).data

        slice = data.readSlice(length: 4 * 1500)
        self.trajectorySensorDData = PackedArray(from: &slice, length: 4000).data
        slice = data.readSlice(length: 4 * 1500)
        self.trajectorySensorCData = PackedArray(from: &slice, length: 4000).data
        slice = data.readSlice(length: 4 * 1500)
        self.trajectorySensorBData = PackedArray(from: &slice, length: 4000).data
        slice = data.readSlice(length: 4 * 1500)
        self.trajectorySensorAData = PackedArray(from: &slice, length: 4000).data
    }
}
