//
//  IconButton.swift
//  Just Start
//
//  아이콘 버튼 컴포넌트

import SwiftUI

// 아이콘 버튼 (촬영/앨범 등)
struct IconButton: View {
    let icon: String
    let label: String
    let height: CGFloat
    let action: () -> Void

    @Environment(\.colorScheme) var colorScheme

    init(
        icon: String,
        label: String,
        height: CGFloat = 100,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.label = label
        self.height = height
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                Text(label)
                    .font(.caption.bold())
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .foregroundColor(colorScheme == .dark ? .white : .black)
            .background(colorScheme == .dark ? Color.surfaceDark : Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// 아이콘 버튼 스타일 (PhotosPicker 등에 적용)
struct IconButtonStyle: View {
    let icon: String
    let label: String
    let height: CGFloat

    @Environment(\.colorScheme) var colorScheme

    init(icon: String, label: String, height: CGFloat = 100) {
        self.icon = icon
        self.label = label
        self.height = height
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
            Text(label)
                .font(.caption.bold())
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .foregroundColor(colorScheme == .dark ? .white : .black)
        .background(colorScheme == .dark ? Color.surfaceDark : Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    HStack(spacing: 12) {
        IconButton(icon: "camera.fill", label: "촬영") {}
        IconButtonStyle(icon: "photo.on.rectangle", label: "앨범")
    }
    .padding()
}
