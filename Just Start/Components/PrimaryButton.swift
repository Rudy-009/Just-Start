//
//  PrimaryButton.swift
//  Just Start
//
//  Primary 액션 버튼

import SwiftUI

// Primary 버튼
struct PrimaryButton: View {
    let title: String
    let icon: String?
    let isEnabled: Bool
    let action: () -> Void

    init(
        _ title: String,
        icon: String? = nil,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                    .font(.headline.bold())

                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .bold))
                }
            }
            .foregroundColor(isEnabled ? .backgroundDark : .gray)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(isEnabled ? Color.primary : Color.gray.opacity(0.3))
            .cornerRadius(12)
        }
        .disabled(!isEnabled)
    }
}

// Secondary 버튼 (텍스트 링크)
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        PrimaryButton("시작하기", icon: "arrow.right") {}
        PrimaryButton("비활성화", isEnabled: false) {}
        SecondaryButton(title: "나중에 하기") {}
    }
    .padding()
}
