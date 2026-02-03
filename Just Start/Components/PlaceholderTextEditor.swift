//
//  PlaceholderTextEditor.swift
//  Just Start
//
//  플레이스홀더가 있는 TextEditor

import SwiftUI

// 플레이스홀더 TextEditor
struct PlaceholderTextEditor: View {
    @Binding var text: String
    let placeholder: String
    let minHeight: CGFloat

    @Environment(\.colorScheme) var colorScheme

    init(
        text: Binding<String>,
        placeholder: String,
        minHeight: CGFloat = 100
    ) {
        self._text = text
        self.placeholder = placeholder
        self.minHeight = minHeight
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .font(.body)
                .frame(minHeight: minHeight)
                .scrollContentBackground(.hidden)
                .padding(12)
                .background(colorScheme == .dark ? Color.surfaceDark : Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )

            if text.isEmpty {
                Text(placeholder)
                    .font(.body)
                    .foregroundColor(.gray.opacity(0.5))
                    .padding(16)
                    .allowsHitTesting(false)
            }
        }
    }
}

#Preview {
    PlaceholderTextEditor(
        text: .constant(""),
        placeholder: "내용을 입력하세요..."
    )
    .padding()
}
