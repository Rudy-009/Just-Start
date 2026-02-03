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

    var body: some View {
        NavigationView {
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
                    ElapsedTimeBadge(time: elapsedTime)

                    // 사진 섹션
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("사진", icon: "photo")

                        if let photoData, let uiImage = UIImage(data: photoData) {
                            // 선택된 사진 미리보기
                            PhotoPreview(image: uiImage) {
                                self.photoData = nil
                            }
                        } else {
                            // 사진 선택 버튼
                            HStack(spacing: 12) {
                                IconButton(icon: "camera.fill", label: "촬영") {
                                    showingCamera = true
                                }

                                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                    IconButtonStyle(icon: "photo.on.rectangle", label: "앨범")
                                }
                            }
                        }
                    }

                    // 메모 섹션
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("메모", icon: "pencil")
                        PlaceholderTextEditor(
                            text: $note,
                            placeholder: "지금 진행 상황을 적어보세요..."
                        )
                    }

                    // 저장 버튼
                    PrimaryButton("저장하기", isEnabled: canSave) {
                        saveMilestone()
                    }

                    // 건너뛰기
                    SecondaryButton(title: "나중에 기록하기") {
                        dismiss()
                    }
                }
                .padding()
            }
            .appBackground()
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

// MARK: - 경과 시간 뱃지
struct ElapsedTimeBadge: View {
    let time: TimeInterval

    var body: some View {
        HStack {
            Image(systemName: "clock")
                .foregroundColor(.primary)
            Text(TimeFormatter.formatElapsed(time))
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
    }
}

// MARK: - 사진 미리보기
struct PhotoPreview: View {
    let image: UIImage
    let onRemove: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .shadow(radius: 2)
            }
            .padding(8)
        }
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
