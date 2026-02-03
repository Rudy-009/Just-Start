//
//  ExecutionView.swift
//  Just Start
//
//  실행 화면 - 경과 시간, 마일스톤 기록, 넛지 기능

import SwiftUI
import PhotosUI
import Combine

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

    private let nudgeInterval: TimeInterval = 15 * 60

    var body: some View {
        ZStack {
            // 배경
            (colorScheme == .dark ? Color.backgroundDark : Color.backgroundLight)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 상단: 작업명
                VStack(spacing: 8) {
                    Text(sessionInfo.task)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal)
                }
                .padding(.top, 20)

                Spacer()

                // 중앙: 경과 시간
                VStack(spacing: 16) {
                    Text(formatElapsedTime(elapsedTime))
                        .font(.system(size: 72, weight: .bold, design: .monospaced))
                        .foregroundColor(colorScheme == .dark ? .white : .black)

                    Text("경과 시간")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()

                // 넛지 메시지
                if showNudge {
                    NudgeView(
                        elapsedMinutes: Int(elapsedTime - lastMilestoneTime) / 60,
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
                Button(action: {
                    showingMilestoneEntry = true
                }) {
                    HStack(spacing: 16) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                        Text("마일스톤 기록하기")
                            .font(.headline)
                    }
                    .foregroundColor(.backgroundDark)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.primary)
                    .cornerRadius(16)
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
                VStack(spacing: 8) {
                    ZStack {
                        // 배경 프로그레스
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 56)

                        // 프로그레스 바
                        GeometryReader { geometry in
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.red.opacity(0.6))
                                .frame(width: geometry.size.width * finishProgress)
                        }
                        .frame(height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // 텍스트
                        HStack {
                            Image(systemName: "stop.fill")
                            Text(isFinishPressed ? "계속 누르세요..." : "길게 눌러서 종료")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    }
                    .frame(height: 56)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in
                                if !isFinishPressed {
                                    isFinishPressed = true
                                    startFinishTimer()
                                }
                            }
                            .onEnded { _ in
                                cancelFinish()
                            }
                    )

                    Text("Finish")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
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
    }

    // 경과 시간 포맷팅
    private func formatElapsedTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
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

// 넛지 뷰
struct NudgeView: View {
    let elapsedMinutes: Int
    let onRecord: () -> Void
    let onDismiss: () -> Void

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

            Text(nudgeMessage)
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
    }

    private var nudgeMessage: String {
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
