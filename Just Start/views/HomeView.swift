//
//  HomeView.swift
//  Just Start
//
//  홈 화면 - 입력 + 시작 버튼

import SwiftUI

struct HomeView: View {
    @Binding var path: NavigationPath
    @State private var task: String = ""
    @FocusState private var isInputFocused: Bool
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            // 배경
            (colorScheme == .dark ? Color.backgroundDark : Color.backgroundLight)
                .ignoresSafeArea()

            // 장식용 배경 글로우
            Circle()
                .fill(Color.primary.opacity(0.08))
                .blur(radius: 150)
                .offset(y: -200)

            VStack(spacing: 0) {
                Spacer()

                // 메인 콘텐츠
                VStack(spacing: 32) {
                    // 슬로건
                    VStack(spacing: 8) {
                        Text("Just Start")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(colorScheme == .dark ? .white : .black)

                        Text("계획하지 말고, 일단 시작하세요")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    // Input
                    VStack(spacing: 16) {
                        ZStack(alignment: .topLeading) {
                            TextEditor(text: $task)
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                                .frame(minHeight: 120, maxHeight: 180)
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .focused($isInputFocused)

                            if task.isEmpty {
                                Text("지금 당장 할 일을 입력하세요")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundColor(.gray.opacity(0.5))
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                    .allowsHitTesting(false)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(colorScheme == .dark ? Color.surfaceDark : Color.white)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    isInputFocused ? Color.primary.opacity(0.5) : Color.gray.opacity(0.2),
                                    lineWidth: isInputFocused ? 2 : 1
                                )
                        )
                    }
                    .padding(.horizontal)
                }

                Spacer()

                // Start Button
                Button(action: startSession) {
                    HStack(spacing: 12) {
                        Text("Just Start")
                            .font(.system(size: 18, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(task.isEmpty ? .gray : Color.backgroundDark)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(
                        task.isEmpty
                            ? Color.gray.opacity(0.3)
                            : Color.primary
                    )
                    .cornerRadius(16)
                    .shadow(
                        color: task.isEmpty ? .clear : .primary.opacity(0.4),
                        radius: 20,
                        y: 10
                    )
                }
                .disabled(task.isEmpty)
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .onTapGesture {
            isInputFocused = false
        }
    }

    // 세션 시작
    private func startSession() {
        guard !task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let sessionInfo = SessionInfo(task: task.trimmingCharacters(in: .whitespacesAndNewlines))
        path.append(sessionInfo)
    }
}

#Preview {
    HomeView(path: .constant(NavigationPath()))
}
