//
//  SectionLabel.swift
//  Just Start
//
//  섹션 라벨 컴포넌트

import SwiftUI

// 섹션 라벨
struct SectionLabel: View {
    let title: String
    let icon: String

    init(_ title: String, icon: String) {
        self.title = title
        self.icon = icon
    }

    var body: some View {
        Label(title, systemImage: icon)
            .font(.subheadline.weight(.medium))
            .foregroundColor(.gray)
    }
}

// 헤드라인 섹션 라벨
struct HeadlineSectionLabel: View {
    let title: String
    let icon: String

    @Environment(\.colorScheme) var colorScheme

    init(_ title: String, icon: String) {
        self.title = title
        self.icon = icon
    }

    var body: some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundColor(colorScheme == .dark ? .white : .black)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        SectionLabel("사진", icon: "photo")
        SectionLabel("메모", icon: "pencil")
        HeadlineSectionLabel("실행의 흔적", icon: "clock.arrow.circlepath")
    }
    .padding()
}
