//
//  LiveActivityManager.swift
//  Just Start
//
//  Live Activity 시작/업데이트/종료 관리

import ActivityKit
import Foundation

@MainActor
class LiveActivityManager {
    static let shared = LiveActivityManager()

    private var currentActivity: Activity<JustStartAttributes>?

    private init() {}

    // Live Activity 시작
    func start(task: String, startTime: Date) {
        // 기존 Activity 종료
        Task {
            await end()
        }

        // ActivityKit 지원 여부 확인
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities 미지원")
            return
        }

        let attributes = JustStartAttributes(
            taskName: task,
            startTime: startTime
        )

        let initialState = JustStartAttributes.ContentState(
            showNudge: false,
            milestoneCount: 0
        )

        let content = ActivityContent(
            state: initialState,
            staleDate: nil  // 8시간 후 자동 종료
        )

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            print("Live Activity 시작: \(currentActivity?.id ?? "unknown")")
        } catch {
            print("Live Activity 시작 실패: \(error)")
        }
    }

    // 상태 업데이트
    func update(showNudge: Bool, milestoneCount: Int) async {
        guard let activity = currentActivity else { return }

        let updatedState = JustStartAttributes.ContentState(
            showNudge: showNudge,
            milestoneCount: milestoneCount
        )

        let content = ActivityContent(
            state: updatedState,
            staleDate: nil
        )

        await activity.update(content)
    }

    // Live Activity 종료
    func end() async {
        guard let activity = currentActivity else { return }

        let finalState = JustStartAttributes.ContentState(
            showNudge: false,
            milestoneCount: 0
        )

        let content = ActivityContent(
            state: finalState,
            staleDate: nil
        )

        await activity.end(content, dismissalPolicy: .immediate)
        currentActivity = nil
        print("Live Activity 종료")
    }
}
