//
//  JustStartLiveActivity.swift
//  JustStartWidgetExtension
//
//  Live Activity UI - 잠금화면/다이나믹 아일랜드

import ActivityKit
import WidgetKit
import SwiftUI

struct JustStartLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: JustStartAttributes.self) { context in
            // 잠금화면 UI
            LockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded (길게 눌렀을 때)
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        Image(systemName: "timer")
                            .font(.title2)
                        Text(context.attributes.taskName)
                            .font(.headline)
                            .lineLimit(1)
                    }
                    .foregroundColor(.primary)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    // 경과 시간 (자동 업데이트)
                    Text(context.attributes.startTime, style: .timer)
                        .font(.title2.monospacedDigit())
                        .foregroundColor(.primary)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        // 마일스톤 카운트
                        if context.state.milestoneCount > 0 {
                            Label("\(context.state.milestoneCount)개 기록", systemImage: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        // 마일스톤 버튼 (딥링크)
                        Link(destination: URL(string: "juststart://milestone")!) {
                            HStack(spacing: 4) {
                                Image(systemName: "plus.circle.fill")
                                Text("기록하기")
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.primary.opacity(0.15))
                            .cornerRadius(16)
                        }
                    }
                }

                DynamicIslandExpandedRegion(.center) {
                    // 넛지 메시지
                    if context.state.showNudge {
                        Text("흔적을 남겨볼까요?")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            } compactLeading: {
                // Compact 왼쪽 - 아이콘
                Image(systemName: "timer")
                    .foregroundColor(.primary)
            } compactTrailing: {
                // Compact 오른쪽 - 경과 시간
                Text(context.attributes.startTime, style: .timer)
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.primary)
            } minimal: {
                // Minimal - 아이콘만
                Image(systemName: "timer")
                    .foregroundColor(.primary)
            }
        }
    }
}

// MARK: - 잠금화면 뷰
struct LockScreenView: View {
    let context: ActivityViewContext<JustStartAttributes>

    var body: some View {
        VStack(spacing: 12) {
            // 상단: 작업명 + 경과 시간
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.attributes.taskName)
                        .font(.headline)
                        .lineLimit(1)

                    // 마일스톤 카운트
                    if context.state.milestoneCount > 0 {
                        Text("\(context.state.milestoneCount)개의 마일스톤")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // 경과 시간 (시스템 자동 업데이트)
                Text(context.attributes.startTime, style: .timer)
                    .font(.system(.title, design: .monospaced))
                    .fontWeight(.bold)
            }

            // 넛지 메시지
            if context.state.showNudge {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundColor(.orange)
                    Text("지금 무엇을 하고 있나요?")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Spacer()
                }
            }

            // 하단: 마일스톤 버튼
            Link(destination: URL(string: "juststart://milestone")!) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("마일스톤 기록하기")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.primary.opacity(0.15))
                .cornerRadius(12)
            }
        }
        .padding()
    }
}

// MARK: - Preview
#Preview("Lock Screen", as: .content, using: JustStartAttributes(
    taskName: "블로그 초안 쓰기",
    startTime: Date()
)) {
    JustStartLiveActivity()
} contentStates: {
    JustStartAttributes.ContentState(showNudge: false, milestoneCount: 0)
    JustStartAttributes.ContentState(showNudge: true, milestoneCount: 2)
}
