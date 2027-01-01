import ActivityKit
import Foundation

/// Keeps a Live Activity on the Lock Screen / Dynamic Island while a countdown runs,
/// so the timer stays visible whatever app is open, and Focus modes don't hide it.
@MainActor
enum LiveTimer {
    static func start(for m: Morning) async {
        await end()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = TimerAttributes(title: m.activity, isAction: m.isAction,
                                         startedAt: m.startedAt, deadline: m.deadline, failTime: m.failTime)
        let overdue = Date() >= m.deadline
        // after the deadline the activity goes stale and the widget switches to "overdue" by itself
        let content = ActivityContent(state: TimerAttributes.ContentState(overdue: overdue),
                                      staleDate: overdue ? m.failTime : m.deadline)
        _ = try? ActivityKit.Activity<TimerAttributes>.request(attributes: attributes, content: content, pushType: nil)
    }

    /// Called when the app comes to the front: put the activity back if it was swiped away,
    /// or remove it if nothing is running.
    static func sync(with m: Morning?) async {
        guard let m, m.isRunning else {
            await end()
            return
        }
        let live = ActivityKit.Activity<TimerAttributes>.activities.filter { $0.activityState == .active || $0.activityState == .stale }
        if live.contains(where: { $0.attributes.startedAt == m.startedAt }) { return }
        await start(for: m)
    }

    static func end() async {
        for activity in ActivityKit.Activity<TimerAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
