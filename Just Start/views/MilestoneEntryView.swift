//
//  MilestoneEntryView.swift
//  Just Start
//
//  마일스톤 입력 화면 - 사진 또는 텍스트 메모

import SwiftUI
import PhotosUI

struct MilestoneEntryView: View {
    let elapsedTime: TimeInterval
    let onSave: (Milestone) -> Void

    @State private var note: String = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showingCamera = false

    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        NavigationView {
            ZStack {
                (colorScheme == .dark ? Color.backgroundDark : Color.backgroundLight)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // 헤더
                        VStack(spacing: 8) {
                            Text("마일스톤 기록")
                                .font(.title2.bold())
                            Text("지금 이 순간을 남겨보세요")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 8)

                        // 경과 시간 표시
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.primary)
                            Text(formatTime(elapsedTime))
                                .font(.subheadline.monospaced())
                                .foregroundColor(.primary)
                            Text("경과")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.primary.opacity(0.1))
                        .cornerRadius(20)

                        // 사진 섹션
                        VStack(alignment: .leading, spacing: 12) {
                            Label("사진", systemImage: "photo")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.gray)

                            if let photoData, let uiImage = UIImage(data: photoData) {
                                // 선택된 사진 미리보기
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 200)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))

                                    Button(action: { self.photoData = nil }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .shadow(radius: 2)
                                    }
                                    .padding(8)
                                }
                            } else {
                                // 사진 선택 버튼
                                HStack(spacing: 12) {
                                    // 카메라 버튼
                                    Button(action: { showingCamera = true }) {
                                        VStack(spacing: 12) {
                                            Image(systemName: "camera.fill")
                                                .font(.title)
                                            Text("촬영")
                                                .font(.caption.bold())
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 100)
                                        .foregroundColor(colorScheme == .dark ? .white : .black)
                                        .background(colorScheme == .dark ? Color.surfaceDark : Color.white)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                        )
                                    }

                                    // 앨범 선택
                                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                        VStack(spacing: 12) {
                                            Image(systemName: "photo.on.rectangle")
                                                .font(.title)
                                            Text("앨범")
                                                .font(.caption.bold())
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 100)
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
                        }

                        // 메모 섹션
                        VStack(alignment: .leading, spacing: 12) {
                            Label("메모", systemImage: "pencil")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.gray)

                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $note)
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

                                if note.isEmpty {
                                    Text("지금 진행 상황을 적어보세요...")
                                        .font(.body)
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(16)
                                        .allowsHitTesting(false)
                                }
                            }
                        }

                        // 저장 버튼
                        Button(action: saveMilestone) {
                            Text("저장하기")
                                .font(.headline.bold())
                                .foregroundColor(.backgroundDark)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    canSave ? Color.primary : Color.gray.opacity(0.3)
                                )
                                .cornerRadius(12)
                        }
                        .disabled(!canSave)

                        // 건너뛰기
                        Button(action: { dismiss() }) {
                            Text("나중에 기록하기")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .onChange(of: selectedPhoto) { _, newValue in
            loadPhoto(from: newValue)
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraView(photoData: $photoData)
        }
    }

    // 저장 가능 여부
    private var canSave: Bool {
        !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || photoData != nil
    }

    // 시간 포맷팅
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    // 사진 로드
    private func loadPhoto(from item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self) {
                await MainActor.run {
                    photoData = data
                }
            }
        }
    }

    // 마일스톤 저장
    private func saveMilestone() {
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        let content: MilestoneType
        if let photoData {
            if trimmedNote.isEmpty {
                content = .photo(photoData)
            } else {
                content = .textWithPhoto(trimmedNote, photoData)
            }
        } else {
            content = .text(trimmedNote)
        }

        let milestone = Milestone(
            timestamp: Date(),
            elapsedTime: elapsedTime,
            content: content
        )

        onSave(milestone)
        dismiss()
    }
}

// 카메라 뷰 (UIKit 래핑)
struct CameraView: UIViewControllerRepresentable {
    @Binding var photoData: Data?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView

        init(_ parent: CameraView) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.photoData = image.jpegData(compressionQuality: 0.8)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    MilestoneEntryView(elapsedTime: 1234) { _ in }
}
