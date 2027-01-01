import ActivityKit
import Foundation

/// The running countdown shown on the Lock Screen and in the Dynamic Island.
/// Compiled into both the app and the MorningLive widget extension.
struct TimerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var overdue: Bool
    }

    var title: String
    var isAction: Bool
    var startedAt: Date
    var deadline: Date
    var failTime: Date
}
