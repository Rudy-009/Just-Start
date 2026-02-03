//
//  SessionData.swift
//  Just Start
//
//  세션(Session) 및 마일스톤(Milestone) 데이터 모델

import Foundation
import SwiftUI

// 마일스톤 타입
enum MilestoneType: Hashable {
    case text(String)           // 텍스트 메모
    case photo(Data)            // 사진 데이터
    case textWithPhoto(String, Data) // 텍스트 + 사진
}

// 마일스톤 항목
struct Milestone: Identifiable, Hashable {
    let id = UUID()
    let timestamp: Date         // 기록 시점
    let elapsedTime: TimeInterval // 시작부터 경과 시간
    let content: MilestoneType

    // 경과 시간 포맷팅 (HH:MM:SS)
    var formattedElapsedTime: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    // 실제 시간 포맷팅 (HH:MM AM/PM)
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: timestamp)
    }
}

// 세션 정보 (네비게이션용)
struct SessionInfo: Hashable {
    let task: String
    let startTime: Date

    init(task: String) {
        self.task = task
        self.startTime = Date()
    }
}

// 완료된 세션 결과
struct SessionResult: Hashable {
    let task: String
    let startTime: Date
    let endTime: Date
    let milestones: [Milestone]

    // 총 소요 시간
    var totalDuration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }

    // 포맷팅된 총 시간
    var formattedTotalTime: String {
        let hours = Int(totalDuration) / 3600
        let minutes = (Int(totalDuration) % 3600) / 60
        let seconds = Int(totalDuration) % 60

        if hours > 0 {
            return String(format: "%d시간 %d분", hours, minutes)
        } else if minutes > 0 {
            return String(format: "%d분 %d초", minutes, seconds)
        } else {
            return String(format: "%d초", seconds)
        }
    }

    // Hashable 구현
    static func == (lhs: SessionResult, rhs: SessionResult) -> Bool {
        lhs.task == rhs.task && lhs.startTime == rhs.startTime
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(task)
        hasher.combine(startTime)
    }
}
