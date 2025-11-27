import SwiftUI
import PhotosUI


struct PhotoPicker: UIViewControllerRepresentable {
    @Environment(\.presentationMode) var presentationMode
    var onComplete: ([UIImage]) -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .images
        config.selectionLimit = 0 
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker
        init(_ parent: PhotoPicker) { self.parent = parent }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.presentationMode.wrappedValue.dismiss()
            let group = DispatchGroup()
            var images: [UIImage] = []
            for res in results {
                group.enter()
                if res.itemProvider.canLoadObject(ofClass: UIImage.self) {
                    res.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                        if let img = object as? UIImage { images.append(img) }
                        group.leave()
                    }
                } else { group.leave() }
            }
            group.notify(queue: .main) {
                self.parent.onComplete(images)
            }
        }
    }
}
