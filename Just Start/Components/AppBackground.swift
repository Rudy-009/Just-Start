//
//  AppBackground.swift
//  Just Start
//
//  앱 전체 배경 컴포넌트

import SwiftUI

// 앱 공통 배경
struct AppBackground: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        (colorScheme == .dark ? Color.backgroundDark : Color.backgroundLight)
            .ignoresSafeArea()
    }
}

// View Extension - 배경 적용
extension View {
    func appBackground() -> some View {
        ZStack {
            AppBackground()
            self
        }
    }
}
