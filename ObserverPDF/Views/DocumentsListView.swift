import SwiftUI

struct DocumentsListView: View {
    @StateObject var vm = DocumentsViewModel()
    @State private var showPicker = false
    @State private var showPhoto = false
    @State private var showShare = false
    @State private var shareURL: URL?
    @State private var selectedDoc: SavedPDF?
    @State private var mergeSource: SavedPDF? = nil
    @State private var selectingMerge = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    Button(action: { showPhoto = true }) {
                        Label("Добавить изображения из галереи", systemImage: "photo.on.rectangle")
                    }
                    Button(action: { showPicker = true }) {
                        Label("Открыть файл (PDF / Image / TXT)", systemImage: "folder")
                    }
                }

                if selectingMerge {
                    Text("Выберите документ для объединения со «\(mergeSource?.title ?? "")»")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.vertical, 4)

                    Button(role: .cancel) {
                        cancelMerge()
                    } label: {
                        Label("Отменить объединение", systemImage: "xmark.circle")
                    }
                }

                Section {
                    ForEach(vm.documents) { doc in
                        HStack(spacing: 12) {
                            PDFThumbnailView(url: doc.url)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(doc.title)
                                    .font(.headline)
                                    .lineLimit(1)

                                HStack(spacing: 8) {
                                    Text(doc.fileExtension)
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.secondary.opacity(0.1))
                                        .cornerRadius(4)

                                    Text(doc.createdAt, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()

                            if selectingMerge, mergeSource?.id == doc.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectingMerge {
                                handleMergeSelection(second: doc)
                            } else {
                                selectedDoc = doc
                            }
                        }
                        .contextMenu {
                            Button("Открыть") { selectedDoc = doc }
                            Button("Поделиться") { shareURL = doc.url; showShare = true }
                            Button("Объединить") { startMerge(with: doc) }
                            Button("Удалить", role: .destructive) { vm.removeDocument(doc) }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Документы PDF")
            .sheet(item: $selectedDoc) { doc in
                PDFReaderView(viewModel: PDFEditorViewModel(url: doc.url), documentsVM: vm)
            }
            .sheet(isPresented: $showPicker) {
                DocumentPicker { url in
                    vm.importFile(at: url)
                }
            }
            .sheet(isPresented: $showPhoto) {
                PhotoPicker { images in
                    let editor = PDFEditorViewModel()
                    if let out = editor.createPDF(from: images) {
                        vm.addDocument(at: out)
                    }
                }
            }
            .sheet(isPresented: $showShare) {
                if let url = shareURL {
                    ShareSheet(activityItems: [url])
                }
            }
        }
    }

    // MARK: - Merge helpers

    private func startMerge(with doc: SavedPDF) {
        mergeSource = doc
        selectingMerge = true
    }

    private func handleMergeSelection(second: SavedPDF) {
        guard let first = mergeSource else { return }
        selectingMerge = false
        mergeSource = nil

        guard first.id != second.id else { return }

        vm.merge(first: first, second: second)
    }

    private func cancelMerge() {
        selectingMerge = false
        mergeSource = nil
    }
}
