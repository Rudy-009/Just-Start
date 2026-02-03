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
        VStack(spacing: 0) {
            // 스크롤 콘텐츠
            ScrollView {
                VStack(spacing: 32) {
                    // 축하 헤더
                    CompletionHeader()

                    // 총 시간 카드
                    TotalTimeCard(time: result.formattedTotalTime)

                    // 작업명
                    TaskInfoSection(task: result.task)

                    // 타임라인
                    if !result.milestones.isEmpty {
                        TimelineSection(
                            result: result,
                            iconForMilestone: iconForMilestone
                        )
                    } else {
                        EmptyMilestoneView()
                    }

                    // 성과 기록
                    VStack(alignment: .leading, spacing: 12) {
                        HeadlineSectionLabel("오늘의 성과", icon: "star")
                        PlaceholderTextEditor(
                            text: $achievement,
                            placeholder: "오늘 무엇을 이뤘나요? 간단히 정리해보세요..."
                        )
                    }
                    .padding(.horizontal)

                    // 여백
                    Spacer()
                        .frame(height: 120)
                }
            }

            // 하단 버튼
            BottomButtonBar(
                primaryTitle: "완료",
                primaryAction: completeSession,
                secondaryTitle: "공유하기",
                secondaryIcon: "square.and.arrow.up"
            )
        }
        .appBackground()
        .navigationBarBackButtonHidden(true)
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

// MARK: - 완료 헤더
struct CompletionHeader: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 16) {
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
    }
}

// MARK: - 총 시간 카드
struct TotalTimeCard: View {
    let time: String

    var body: some View {
        VStack(spacing: 8) {
            Text(time)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.primary)

            Text("총 몰입 시간")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .cardStyle(strokeColor: Color.primary.opacity(0.3))
        .padding(.horizontal)
    }
}

// MARK: - 작업 정보 섹션
struct TaskInfoSection: View {
    let task: String

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("작업", systemImage: "doc.text")
                .font(.caption.weight(.medium))
                .foregroundColor(.gray)

            Text(task)
                .font(.headline)
                .foregroundColor(colorScheme == .dark ? .white : .black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }
}

// MARK: - 타임라인 섹션
struct TimelineSection: View {
    let result: SessionResult
    let iconForMilestone: (Milestone) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HeadlineSectionLabel("실행의 흔적", icon: "clock.arrow.circlepath")

            // 시작 마커
            TimelineRow(
                icon: "play.fill",
                iconColor: .primary,
                time: TimeFormatter.formatTime(result.startTime),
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
                time: TimeFormatter.formatTime(result.endTime),
                elapsed: TimeFormatter.formatElapsed(result.totalDuration),
                content: .text("완료"),
                isLast: true
            )
        }
        .padding(.horizontal)
    }
}

// MARK: - 빈 마일스톤 뷰
struct EmptyMilestoneView: View {
    var body: some View {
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
        .cardStyle()
        .padding(.horizontal)
    }
}

// MARK: - 하단 버튼 바
struct BottomButtonBar: View {
    let primaryTitle: String
    let primaryAction: () -> Void
    var secondaryTitle: String? = nil
    var secondaryIcon: String? = nil
    var secondaryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            PrimaryButton(primaryTitle, action: primaryAction)

            if let secondaryTitle {
                Button(action: secondaryAction ?? {}) {
                    if let secondaryIcon {
                        Label(secondaryTitle, systemImage: secondaryIcon)
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.gray)
                    } else {
                        Text(secondaryTitle)
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.gray)
                    }
                }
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
