//
//  PDFThumbnailView.swift
//  ObserverPDF
//
//  Created by Alina Bikkinina on 27.11.2025.
//

import SwiftUI
import PDFKit

struct PDFThumbnailView: View {
    let url: URL
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(0.8, contentMode: .fit)
                    .cornerRadius(4)
            } else {
                Rectangle()
                    .fill(Color.secondary.opacity(0.1))
                    .overlay {
                        Image(systemName: "doc.richtext")
                            .imageScale(.large)
                            .foregroundColor(.secondary)
                    }
            }
        }
        .frame(width: 40, height: 50)
        .onAppear {
            generateThumbnailIfNeeded()
        }
    }

    private func generateThumbnailIfNeeded() {
        guard image == nil else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            let doc = PDFDocument(url: url)
            let page = doc?.page(at: 0)
            let thumb = page?.thumbnail(of: CGSize(width: 80, height: 100), for: .cropBox)
            DispatchQueue.main.async {
                self.image = thumb
            }
        }
    }
}
