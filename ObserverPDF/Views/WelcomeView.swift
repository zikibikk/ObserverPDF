//
//  WelcomeView.swift
//  ObserverPDF
//
//  Created by Alina Bikkinina on 27.11.2025.
//
import SwiftUI

struct WelcomeView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "doc.richtext")
                    .font(.system(size: 64))
                    .padding()
                    .background(
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                    )

                Text("PDF Studio")
                    .font(.largeTitle.bold())

                Text("""
Приложение для работы с PDF-документами:
• добавляйте фото и файлы,
• конвертируйте их в PDF,
• редактируйте страницы,
• объединяйте документы.
""")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

                Spacer()

                NavigationLink {
                    DocumentsListView()
                } label: {
                    Text("Начать работу")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal)
                }

                Spacer(minLength: 32)
            }
            .navigationTitle("Добро пожаловать")
        }
    }
}

