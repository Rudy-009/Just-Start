//
//  TimeFormatter.swift
//  Just Start
//
//  시간 포맷팅 유틸리티

import Foundation

// 시간 포맷터
enum TimeFormatter {
    // 경과 시간 포맷팅 (HH:MM:SS 또는 MM:SS)
    static func formatElapsed(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    // 시각 포맷팅 (h:mm a)
    static func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    // 전체 포맷팅 (HH:MM:SS 항상 표시)
    static func formatFull(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
