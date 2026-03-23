import Foundation

enum ArpStyle: String, CaseIterable, Identifiable {
    case dreamcore
    case nightcore
    case liminal
    case sparkle

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dreamcore: return "Dreamcore"
        case .nightcore: return "Nightcore"
        case .liminal: return "Liminal"
        case .sparkle: return "Sparkle"
        }
    }

    var defaultTempo: Int {
        switch self {
        case .dreamcore: return 120
        case .nightcore: return 168
        case .liminal: return 105
        case .sparkle: return 150
        }
    }

    var defaultVelocity: UInt8 {
        switch self {
        case .dreamcore: return 78
        case .nightcore: return 96
        case .liminal: return 68
        case .sparkle: return 88
        }
    }
}
