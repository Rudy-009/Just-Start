//
//  CardView.swift
//  Just Start
//
//  카드 스타일 컨테이너

import SwiftUI

// 카드 컨테이너
struct CardView<Content: View>: View {
    let cornerRadius: CGFloat
    let strokeColor: Color
    let strokeWidth: CGFloat
    @ViewBuilder let content: Content

    @Environment(\.colorScheme) var colorScheme

    init(
        cornerRadius: CGFloat = 16,
        strokeColor: Color = Color.gray.opacity(0.3),
        strokeWidth: CGFloat = 1,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.strokeColor = strokeColor
        self.strokeWidth = strokeWidth
        self.content = content()
    }

    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark ? Color.surfaceDark : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(strokeColor, lineWidth: strokeWidth)
            )
    }
}

// View Extension - 카드 스타일 적용
extension View {
    func cardStyle(
        cornerRadius: CGFloat = 16,
        strokeColor: Color = Color.gray.opacity(0.3),
        strokeWidth: CGFloat = 1
    ) -> some View {
        modifier(CardStyleModifier(
            cornerRadius: cornerRadius,
            strokeColor: strokeColor,
            strokeWidth: strokeWidth
        ))
    }
}

// 카드 스타일 Modifier
struct CardStyleModifier: ViewModifier {
    let cornerRadius: CGFloat
    let strokeColor: Color
    let strokeWidth: CGFloat

    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark ? Color.surfaceDark : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(strokeColor, lineWidth: strokeWidth)
            )
    }
}
