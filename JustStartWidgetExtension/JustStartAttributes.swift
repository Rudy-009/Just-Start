//
//  JustStartAttributes.swift
//  JustStartWidgetExtension
//
//  Live Activity용 ActivityAttributes 정의 (Widget Extension용 복사본)

import ActivityKit
import Foundation

// Live Activity 정적 속성
struct JustStartAttributes: ActivityAttributes {
    // 세션 시작 시 설정되는 정적 데이터
    var taskName: String
    var startTime: Date

    // 동적으로 업데이트되는 상태
    struct ContentState: Codable, Hashable {
        var showNudge: Bool      // 넛지 메시지 표시 여부
        var milestoneCount: Int  // 기록된 마일스톤 수
    }
}
