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
            AppBackground()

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
                    AppSlogan()

                    // Input
                    TaskInputField(
                        task: $task,
                        isInputFocused: $isInputFocused
                    )
                    .padding(.horizontal)
                }

                Spacer()

                // Start Button
                StartButton(isEnabled: !task.isEmpty) {
                    startSession()
                }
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

// MARK: - 앱 슬로건
struct AppSlogan: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 8) {
            Text("Just Start")
                .font(.system(size: 42, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white : .black)

            Text("계획하지 말고, 일단 시작하세요")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
    }
}

// MARK: - 작업 입력 필드
struct TaskInputField: View {
    @Binding var task: String
    var isInputFocused: FocusState<Bool>.Binding

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $task)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white : .black)
                .frame(minHeight: 120, maxHeight: 180)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .focused(isInputFocused)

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
                    isInputFocused.wrappedValue ? Color.primary.opacity(0.5) : Color.gray.opacity(0.2),
                    lineWidth: isInputFocused.wrappedValue ? 2 : 1
                )
        )
    }
}

// MARK: - 시작 버튼
struct StartButton: View {
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text("Just Start")
                    .font(.system(size: 18, weight: .bold))
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .bold))
            }
            .foregroundColor(isEnabled ? .backgroundDark : .gray)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(isEnabled ? Color.primary : Color.gray.opacity(0.3))
            .cornerRadius(16)
            .shadow(
                color: isEnabled ? .primary.opacity(0.4) : .clear,
                radius: 20,
                y: 10
            )
        }
        .disabled(!isEnabled)
    }
}

#Preview {
    HomeView(path: .constant(NavigationPath()))
}
