//
//  Just_StartApp.swift
//  Just Start
//
//  Created by 이승준 on 1/30/26.
//

import SwiftUI

@main
struct Just_StartApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
    }

    // Deep Link 처리
    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "juststart" else { return }

        switch url.host {
        case "milestone":
            // 마일스톤 입력 화면 열기
            NotificationCenter.default.post(name: .openMilestoneEntry, object: nil)
        default:
            break
        }
    }
}
