//
//  PDFReaderView.swift
//  ObserverPDF
//
//  Created by Alina Bikkinina on 26.11.2025.
//

import SwiftUI

struct PDFReaderView: View {
    @Environment(\.dismiss) var dismiss

    @ObservedObject var viewModel: PDFEditorViewModel
    @ObservedObject var documentsVM: DocumentsViewModel

    @State private var selectedPage: Int? = nil
    @State private var showShare = false

    @State private var showNameAlert = false
    @State private var newFileName = ""

    var body: some View {
        NavigationView {
            VStack {
                if let doc = viewModel.pdfDocument {
                    PDFKitRepresentedView(document: doc, onTapPage: { index in
                        selectedPage = index
                    })
                } else {
                    Text("Документ не загружен")
                }
            }
            .navigationTitle("Документ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {

                    // Rotate
                    Button {
                        if let index = selectedPage {
                            viewModel.rotatePage(at: index)
                        }
                    } label: {
                        Image(systemName: "rotate.right")
                    }

                    // SAVE (СОХРАНИТЬ В ПРИЛОЖЕНИЕ)
                    Button {
                        newFileName = "Новый документ"
                        showNameAlert = true
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }

                    // Share
                    Button {
                        showShare = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }

                    // Delete page
                    Button(role: .destructive) {
                        if let index = selectedPage {
                            viewModel.removePage(at: index)
                            selectedPage = nil
                        }
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
        .sheet(isPresented: $showShare) {
            if let t = viewModel.tempURL {
                ShareSheet(activityItems: [t])
            }
        }
        .alert("Введите имя файла", isPresented: $showNameAlert) {
            TextField("Имя файла", text: $newFileName)

            Button("Сохранить") {
                if let temp = viewModel.tempURL {
                    documentsVM.addDocument(at: temp, name: newFileName)
                    dismiss()
                }
            }

            Button("Отмена", role: .cancel) {}
        }
    }
}
