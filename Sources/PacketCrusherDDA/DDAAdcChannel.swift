import InstrumentValue
import PacketCrusher

public enum DDAAdcChannel: Int, Codable, CaseIterable, Sendable, InstrumentAdcChannelNext {
    public static var noChannel: DDAAdcChannel { .none }

    public static var allChannels: [DDAAdcChannel] { Self.allCases }

    public var key: String {
        switch self {
        case .dynode: "MP2"
        case .anode: "MP1"
        case .ionGrid: "QIG"
        case .ionRing: "QIR"
        case .impactTarget: "QT"
        case .trajectorySensor1: "TSA"
        case .trajectorySensor2: "TSB"
        case .trajectorySensor3: "TSC"
        case .trajectorySensor4: "TSD"
        case .none: "NOT DEFINED"
        }
    }

    public var type: InstrumentValueType {
        switch self {
        case .anode, .dynode, .impactTarget, .ionGrid, .ionRing, .trajectorySensor1,
            .trajectorySensor2, .trajectorySensor3, .trajectorySensor4:
            .voltage
        default: .none
        }
    }

    public var formatter: InstrumentValueFormatter {
        switch self {
        case .anode, .dynode, .impactTarget, .ionGrid, .ionRing, .trajectorySensor1,
            .trajectorySensor2, .trajectorySensor3, .trajectorySensor4:
            .highVoltage
        default: .none
        }
    }

    public var range: [Double] {
        switch self {
        default: [self.convert(0), self.convert(0x0FFF)]
        }
    }

    public var scale: Double {
        self.formatter.scale
    }

    public var unit: String {
        self.formatter.unit
    }

    public var description: String {
        "?"
    }

    public var isNone: Bool {
        self == .none
    }

    public init?(rawValue: Int) {
        switch rawValue {
        case Self.dynode.rawValue: self = .dynode
        case Self.anode.rawValue: self = .anode
        case Self.ionGrid.rawValue: self = .ionGrid
        case Self.ionRing.rawValue: self = .ionRing
        case Self.impactTarget.rawValue: self = .impactTarget
        case Self.trajectorySensor1.rawValue: self = .trajectorySensor1
        case Self.trajectorySensor2.rawValue: self = .trajectorySensor2
        case Self.trajectorySensor3.rawValue: self = .trajectorySensor3
        case Self.trajectorySensor4.rawValue: self = .trajectorySensor4
        default: return nil
        }
    }

    public func convert(_ value: Int) -> Double {
        switch self {
        case .anode, .dynode, .impactTarget, .ionGrid, .ionRing, .trajectorySensor1,
            .trajectorySensor2, .trajectorySensor3, .trajectorySensor4:
            Double(value) / Double(0x0FFF) * 2_000
        default: Double(value)
        }
    }

    public func instrumentValue(for value: Int) -> InstrumentValue {
        InstrumentValue(
            type: type,
            rawValue: value,
            rawName: key,
            name: description,
            doubleValue: convert(value),
            formatter: formatter)

    }

    public init?(key: String) {
        switch key {
        case Self.dynode.key: self = .dynode
        case Self.anode.key: self = .anode
        case Self.ionGrid.key: self = .ionGrid
        case Self.ionRing.key: self = .ionRing
        case Self.impactTarget.key: self = .impactTarget
        case Self.trajectorySensor1.key: self = .trajectorySensor1
        case Self.trajectorySensor2.key: self = .trajectorySensor2
        case Self.trajectorySensor3.key: self = .trajectorySensor3
        case Self.trajectorySensor4.key: self = .trajectorySensor4
        default: return nil
        }
    }

    case dynode = 30
    case anode = 31
    case ionGrid = 32
    case ionRing = 33
    case impactTarget = 34
    case trajectorySensor1 = 35
    case trajectorySensor2 = 36
    case trajectorySensor3 = 37
    case trajectorySensor4 = 38

    case none = 1000
}
