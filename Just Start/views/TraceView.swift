//
//  TraceView.swift
//  Just Start
//
//  결과 리포트 - 실행의 흔적 타임라인

import SwiftUI

struct TraceView: View {
    @Binding var path: NavigationPath
    let result: SessionResult

    @State private var achievement: String = ""
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            (colorScheme == .dark ? Color.backgroundDark : Color.backgroundLight)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 스크롤 콘텐츠
                ScrollView {
                    VStack(spacing: 32) {
                        // 축하 헤더
                        VStack(spacing: 16) {
                            // 체크마크 아이콘
                            ZStack {
                                Circle()
                                    .fill(Color.primary.opacity(0.2))
                                    .frame(width: 80, height: 80)

                                Image(systemName: "checkmark")
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundColor(.primary)
                            }

                            Text("실행 완료!")
                                .font(.title.bold())
                                .foregroundColor(colorScheme == .dark ? .white : .black)

                            Text("계획은 없었지만,\n당신은 이만큼을 해냈습니다")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)

                        // 총 시간 카드
                        VStack(spacing: 8) {
                            Text(result.formattedTotalTime)
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(.primary)

                            Text("총 몰입 시간")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(colorScheme == .dark ? Color.surfaceDark : Color.white)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.primary.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal)

                        // 작업명
                        VStack(alignment: .leading, spacing: 8) {
                            Label("작업", systemImage: "doc.text")
                                .font(.caption.weight(.medium))
                                .foregroundColor(.gray)

                            Text(result.task)
                                .font(.headline)
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                        // 타임라인
                        if !result.milestones.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Label("실행의 흔적", systemImage: "clock.arrow.circlepath")
                                    .font(.headline)
                                    .foregroundColor(colorScheme == .dark ? .white : .black)

                                // 시작 마커
                                TimelineRow(
                                    icon: "play.fill",
                                    iconColor: .primary,
                                    time: formatTime(result.startTime),
                                    elapsed: "00:00",
                                    content: .text("시작"),
                                    isLast: result.milestones.isEmpty
                                )

                                // 마일스톤들
                                ForEach(Array(result.milestones.enumerated()), id: \.element.id) { index, milestone in
                                    TimelineRow(
                                        icon: iconForMilestone(milestone),
                                        iconColor: .primary,
                                        time: milestone.formattedTimestamp,
                                        elapsed: milestone.formattedElapsedTime,
                                        content: milestone.content,
                                        isLast: index == result.milestones.count - 1
                                    )
                                }

                                // 종료 마커
                                TimelineRow(
                                    icon: "checkmark",
                                    iconColor: .primary,
                                    time: formatTime(result.endTime),
                                    elapsed: formatElapsed(result.totalDuration),
                                    content: .text("완료"),
                                    isLast: true
                                )
                            }
                            .padding(.horizontal)
                        } else {
                            // 마일스톤 없는 경우
                            VStack(spacing: 12) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray.opacity(0.5))

                                Text("기록된 마일스톤이 없어요")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)

                                Text("다음엔 실행 중 순간순간을 기록해보세요!")
                                    .font(.caption)
                                    .foregroundColor(.gray.opacity(0.7))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 32)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(colorScheme == .dark ? Color.surfaceDark : Color.white)
                            )
                            .padding(.horizontal)
                        }

                        // 성과 기록
                        VStack(alignment: .leading, spacing: 12) {
                            Label("오늘의 성과", systemImage: "star")
                                .font(.headline)
                                .foregroundColor(colorScheme == .dark ? .white : .black)

                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $achievement)
                                    .font(.body)
                                    .frame(minHeight: 100)
                                    .scrollContentBackground(.hidden)
                                    .padding(12)
                                    .background(colorScheme == .dark ? Color.surfaceDark : Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )

                                if achievement.isEmpty {
                                    Text("오늘 무엇을 이뤘나요? 간단히 정리해보세요...")
                                        .font(.body)
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(16)
                                        .allowsHitTesting(false)
                                }
                            }
                        }
                        .padding(.horizontal)

                        // 여백
                        Spacer()
                            .frame(height: 120)
                    }
                }

                // 하단 버튼
                VStack(spacing: 12) {
                    Button(action: completeSession) {
                        Text("완료")
                            .font(.headline.bold())
                            .foregroundColor(.backgroundDark)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.primary)
                            .cornerRadius(12)
                    }

                    Button(action: {}) {
                        Label("공유하기", systemImage: "square.and.arrow.up")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    // 시간 포맷팅
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    // 경과 시간 포맷팅
    private func formatElapsed(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    // 마일스톤 아이콘
    private func iconForMilestone(_ milestone: Milestone) -> String {
        switch milestone.content {
        case .photo:
            return "photo"
        case .text:
            return "pencil"
        case .textWithPhoto:
            return "photo"
        }
    }

    // 세션 완료
    private func completeSession() {
        path = NavigationPath()
    }
}

// 타임라인 행
struct TimelineRow: View {
    let icon: String
    let iconColor: Color
    let time: String
    let elapsed: String
    let content: MilestoneType
    var isLast: Bool = false

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // 아이콘 + 라인
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(iconColor)
                        .frame(width: 32, height: 32)

                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.backgroundDark)
                }

                if !isLast {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 2)
                        .frame(minHeight: 40)
                }
            }

            // 콘텐츠
            VStack(alignment: .leading, spacing: 6) {
                // 시간 정보
                HStack {
                    Text(time)
                        .font(.caption.bold())
                        .foregroundColor(iconColor)

                    Text("(\(elapsed))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // 내용
                switch content {
                case .text(let text):
                    Text(text)
                        .font(.subheadline)
                        .foregroundColor(colorScheme == .dark ? .white : .black)

                case .photo(let data):
                    if let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                case .textWithPhoto(let text, let data):
                    VStack(alignment: .leading, spacing: 8) {
                        Text(text)
                            .font(.subheadline)
                            .foregroundColor(colorScheme == .dark ? .white : .black)

                        if let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 120)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
            .padding(.bottom, isLast ? 0 : 8)

            Spacer()
        }
    }
}

#Preview {
    TraceView(
        path: .constant(NavigationPath()),
        result: SessionResult(
            task: "블로그 초안 쓰기",
            startTime: Date().addingTimeInterval(-3600),
            endTime: Date(),
            milestones: [
                Milestone(
                    timestamp: Date().addingTimeInterval(-2400),
                    elapsedTime: 1200,
                    content: .text("개요 작성 완료")
                ),
                Milestone(
                    timestamp: Date().addingTimeInterval(-1200),
                    elapsedTime: 2400,
                    content: .text("첫 번째 섹션 마무리")
                )
            ]
        )
    )
}
