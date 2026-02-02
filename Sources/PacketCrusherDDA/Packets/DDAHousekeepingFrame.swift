//
//  DDAHousekeepingFrame.swift
//  PacketCrusherDDA
//
//  Created by lethe on 30.01.26.
//

import PacketCrusher
import ByteSized

public struct DDAHousekeepingFrame: Sendable, Encodable {
    public let timestamp: UInt32
    
    public let payload: Arc<Bytes>
    
    public init<C: CarrierPacket>(carrier: C) {
       var payload = carrier.payload.value.shared()
        
        self.timestamp = payload.readUInt32()
        self.payload = Arc(value: payload)
    }
}
