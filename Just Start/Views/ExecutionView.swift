//
//  ExecutionView.swift
//  Just Start
//
//  실행 화면 - 경과 시간, 마일스톤 기록, 넛지 기능

import SwiftUI
import PhotosUI
import Combine

// Deep Link 알림 이름
extension Notification.Name {
    static let openMilestoneEntry = Notification.Name("openMilestoneEntry")
}

struct ExecutionView: View {
    @Binding var path: NavigationPath
    let sessionInfo: SessionInfo

    // 타이머 상태
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // 마일스톤
    @State private var milestones: [Milestone] = []
    @State private var showingMilestoneEntry = false

    // 넛지 상태
    @State private var lastMilestoneTime: TimeInterval = 0
    @State private var showNudge = false
    @State private var nudgeOpacity: Double = 0

    // 종료 상태
    @State private var isFinishPressed = false
    @State private var finishProgress: CGFloat = 0

    @Environment(\.colorScheme) var colorScheme

    private let nudgeInterval: TimeInterval = 15

    var body: some View {
        VStack(spacing: 0) {
            // 상단: 작업명
            TaskTitle(task: sessionInfo.task)
                .padding(.top, 20)

            Spacer()

            // 중앙: 경과 시간
            ElapsedTimeDisplay(time: elapsedTime)

            Spacer()

            // 넛지 메시지
            if showNudge {
                NudgeView(
                    elapsedMinutes: 60,
                    onRecord: {
                        showingMilestoneEntry = true
                        dismissNudge()
                    },
                    onDismiss: dismissNudge
                )
                .opacity(nudgeOpacity)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.horizontal)
                .padding(.bottom, 20)
            }

            // 마일스톤 퀵 버튼
            PrimaryButton("마일스톤 기록하기", icon: "plus.circle.fill") {
                showingMilestoneEntry = true
            }
            .padding(.horizontal, 24)

            // 마일스톤 카운트
            if !milestones.isEmpty {
                Text("\(milestones.count)개의 마일스톤 기록됨")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.top, 8)
            }

            Spacer()
                .frame(height: 30)

            // 종료 버튼 (Long Press)
            LongPressFinishButton(
                isPressed: $isFinishPressed,
                progress: $finishProgress,
                onStart: startFinishTimer,
                onCancel: cancelFinish
            )
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .appBackground()
        .navigationBarBackButtonHidden(true)
        .onReceive(timer) { _ in
            elapsedTime += 1
            checkNudge()
        }
        .sheet(isPresented: $showingMilestoneEntry) {
            MilestoneEntryView(
                elapsedTime: elapsedTime,
                onSave: { milestone in
                    milestones.append(milestone)
                    lastMilestoneTime = elapsedTime
                    dismissNudge()
                }
            )
            .presentationDetents([.medium, .large])
        }
        .onAppear {
            // Live Activity 시작
            LiveActivityManager.shared.start(
                task: sessionInfo.task,
                startTime: sessionInfo.startTime
            )
        }
        .onChange(of: showNudge) { _, newValue in
            // 넛지 상태 업데이트
            Task {
                await LiveActivityManager.shared.update(
                    showNudge: newValue,
                    milestoneCount: milestones.count
                )
            }
        }
        .onChange(of: milestones.count) { _, newCount in
            // 마일스톤 수 업데이트
            Task {
                await LiveActivityManager.shared.update(
                    showNudge: showNudge,
                    milestoneCount: newCount
                )
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .openMilestoneEntry)) { _ in
            // Deep Link로 마일스톤 입력 열기
            showingMilestoneEntry = true
        }
    }

    // 넛지 체크
    private func checkNudge() {
        let timeSinceLastMilestone = elapsedTime - lastMilestoneTime
        if timeSinceLastMilestone >= nudgeInterval && !showNudge {
            withAnimation(.easeInOut(duration: 0.5)) {
                showNudge = true
                nudgeOpacity = 1
            }
        }
    }

    // 넛지 닫기
    private func dismissNudge() {
        withAnimation(.easeInOut(duration: 0.3)) {
            nudgeOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showNudge = false
        }
    }

    // 종료 타이머 시작
    private func startFinishTimer() {
        withAnimation(.linear(duration: 1.5)) {
            finishProgress = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if isFinishPressed {
                finishSession()
            }
        }
    }

    // 종료 취소
    private func cancelFinish() {
        isFinishPressed = false
        withAnimation(.easeOut(duration: 0.2)) {
            finishProgress = 0
        }
    }

    // 세션 종료
    private func finishSession() {
        timer.upstream.connect().cancel()

        // Live Activity 종료
        Task {
            await LiveActivityManager.shared.end()
        }

        let result = SessionResult(
            task: sessionInfo.task,
            startTime: sessionInfo.startTime,
            endTime: Date(),
            milestones: milestones
        )

        path.removeLast()
        path.append(result)
    }
}

// MARK: - 작업명 타이틀
struct TaskTitle: View {
    let task: String

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Text(task)
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(colorScheme == .dark ? .white : .black)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .padding(.horizontal)
    }
}

// MARK: - 경과 시간 표시
struct ElapsedTimeDisplay: View {
    let time: TimeInterval

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 16) {
            Text(TimeFormatter.formatElapsed(time))
                .font(.system(size: 72, weight: .bold, design: .monospaced))
                .foregroundColor(colorScheme == .dark ? .white : .black)

            Text("경과 시간")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
    }
}

// MARK: - 롱프레스 종료 버튼
struct LongPressFinishButton: View {
    @Binding var isPressed: Bool
    @Binding var progress: CGFloat
    let onStart: () -> Void
    let onCancel: () -> Void

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // 배경
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 56)

                // 프로그레스 바
                GeometryReader { geometry in
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.red.opacity(0.6))
                        .frame(width: geometry.size.width * progress)
                }
                .frame(height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // 텍스트
                HStack {
                    Image(systemName: "stop.fill")
                    Text(isPressed ? "계속 누르세요..." : "길게 눌러서 종료")
                        .fontWeight(.semibold)
                }
                .foregroundColor(colorScheme == .dark ? .white : .black)
            }
            .frame(height: 56)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed {
                            isPressed = true
                            onStart()
                        }
                    }
                    .onEnded { _ in
                        onCancel()
                    }
            )

            Text("Finish")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

// 넛지 뷰
struct NudgeView: View {
    let elapsedMinutes: Int
    let onRecord: () -> Void
    let onDismiss: () -> Void

    // 메시지 상태 (60초마다 변경)
    @State private var currentMessage: String = ""
    @State private var lastMessageMinute: Int = -1

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.primary)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            Text(currentMessage)
                .font(.subheadline)
                .foregroundColor(colorScheme == .dark ? .white : .black)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onRecord) {
                Text("기록 남기기")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.primary.opacity(0.15))
                    .cornerRadius(20)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.surfaceDark : Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.3), lineWidth: 1)
        )
        .onAppear {
            updateMessageIfNeeded()
        }
        .onChange(of: elapsedMinutes) { _, newValue in
            updateMessageIfNeeded()
        }
    }

    // 60초(1분) 간격으로 메시지 변경
    private func updateMessageIfNeeded() {
        let currentMinute = elapsedMinutes
        if currentMinute != lastMessageMinute {
            lastMessageMinute = currentMinute
            currentMessage = generateMessage()
        }
    }

    private func generateMessage() -> String {
        let messages = [
            "벌써 \(elapsedMinutes)분이 흘렀네요! 지금 무엇을 하고 있나요?",
            "작은 흔적을 하나 남겨볼까요?",
            "\(elapsedMinutes)분째 집중 중이시네요. 잠깐 기록해보는 건 어때요?"
        ]
        return messages.randomElement() ?? messages[0]
    }
}

#Preview {
    ExecutionView(
        path: .constant(NavigationPath()),
        sessionInfo: SessionInfo(task: "블로그 초안 쓰기")
    )
}
