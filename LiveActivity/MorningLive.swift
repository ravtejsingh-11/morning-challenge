import ActivityKit
import SwiftUI
import WidgetKit

private let accent = Color(red: 0.98, green: 0.62, blue: 0.25)

@main
struct MorningLiveBundle: WidgetBundle {
    var body: some Widget {
        TimerLiveActivity()
    }
}

struct TimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerAttributes.self) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(.black.opacity(0.85))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let overdue = isOverdue(context)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: overdue ? "bell.and.waves.left.and.right.fill" : "timer")
                        .font(.title2)
                        .foregroundStyle(overdue ? .red : accent)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Countdown(context: context, overdue: overdue)
                        .font(.title2.weight(.semibold))
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.title).font(.headline).lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(caption(context, overdue: overdue))
                        .font(.caption)
                        .foregroundStyle(overdue ? .red : .secondary)
                }
            } compactLeading: {
                Image(systemName: overdue ? "bell.fill" : "timer")
                    .foregroundStyle(overdue ? .red : accent)
            } compactTrailing: {
                Countdown(context: context, overdue: overdue)
                    .frame(maxWidth: 52)
            } minimal: {
                Image(systemName: overdue ? "bell.fill" : "timer")
                    .foregroundStyle(overdue ? .red : accent)
            }
            .keylineTint(accent)
        }
    }
}

private func isOverdue(_ context: ActivityViewContext<TimerAttributes>) -> Bool {
    context.state.overdue || context.isStale
}

private func caption(_ context: ActivityViewContext<TimerAttributes>, overdue: Bool) -> String {
    if overdue { return "Overdue: lost when this hits zero" }
    let by = context.attributes.deadline.formatted(date: .omitted, time: .shortened)
    return context.attributes.isAction ? "Your one small action, by \(by)" : "Start by \(by)"
}

/// Counts down to the deadline, then (once overdue) to the moment the challenge is lost.
/// The system ticks it by itself; the app doesn't need to run.
private struct Countdown: View {
    let context: ActivityViewContext<TimerAttributes>
    let overdue: Bool

    var body: some View {
        let a = context.attributes
        Text(timerInterval: overdue ? a.deadline...a.failTime : a.startedAt...a.deadline, countsDown: true)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .foregroundStyle(overdue ? .red : accent)
    }
}

private struct LockScreenView: View {
    let context: ActivityViewContext<TimerAttributes>

    var body: some View {
        let a = context.attributes
        let overdue = isOverdue(context)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(caption(context, overdue: overdue))
                        .font(.caption)
                        .foregroundStyle(overdue ? .red : .secondary)
                    Text(a.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                Spacer(minLength: 8)
                Countdown(context: context, overdue: overdue)
                    .font(.system(size: 36, weight: .semibold, design: .rounded))
                    .frame(width: 110, alignment: .trailing)
            }
            if overdue {
                ProgressView(timerInterval: a.deadline...a.failTime, countsDown: true) { } currentValueLabel: { }
                    .tint(.red)
            } else {
                ProgressView(timerInterval: a.startedAt...a.deadline, countsDown: false) { } currentValueLabel: { }
                    .tint(accent)
            }
        }
        .padding()
    }
}
