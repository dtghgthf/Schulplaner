//
//  HomeworkDetailView.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 29.08.25.
//

import SwiftUI
import SwiftData
import PhotosUI
import VisionKit

struct HomeworkDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    @Query private var subjects: [Subject]
    
    @Bindable var detailHomework: Homework
    
    let creationView: Bool
    
    private let deviceType = UIDevice.current.userInterfaceIdiom
    
    @State private var selectedImage: UIImage? = nil
    @State private var showingImageViewer = false
    
    // Image picker states
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingDocumentScanner = false
    @State private var selectedPhotoPickerItem: PhotosPickerItem?
    @State private var selectedImageForActions: UIImage? = nil
    @State private var showingImageActions = false
    
    // Animation state for deletions
    @State private var deletingImageIds: Set<UUID> = []

    var body: some View {
        ZStack {
            Form {
                Section {
                    HStack(spacing: 30) {
                        VStack(spacing: 10) {
                            Section {
                                TextField("Exercise", text: $detailHomework.exercise)
                                
                                Divider()
                                
                                TextField("Notes", text: $detailHomework.notes, axis: .vertical)
                                    .lineLimit(8)
                                    .font(.body)
                                    .frame(minHeight: 8 * UIFont.preferredFont(forTextStyle: .body).lineHeight,
                                           maxHeight: 8 * UIFont.preferredFont(forTextStyle: .body).lineHeight)
                            }
                        }
                        
                        if (deviceType != .phone) {
                            Divider()
                            
                            VStack(spacing: 10) {
                                Section {
                                    Picker("Subject", selection: $detailHomework.subject) {
                                        ForEach(subjects) { subject in
                                            Text(subject.name).tag(subject)
                                        }
                                    }
                                    .pickerStyle(.wheel)
                                }
                            }
                            .frame(width: 200)
                        }
                    }
                }
                
                if (deviceType == .phone) {
                    Section {
                        Picker("Subject", selection: $detailHomework.subject) {
                            ForEach(subjects) { subject in
                                Text(subject.name).tag(subject)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                }
                
                Section {
                    HStack {
                        Spacer()
                        DatePicker(
                            "Date",
                            selection: $detailHomework.dueDate,
                            in: Date.now.addingTimeInterval(60*60*24)...Date.distantFuture,
                            displayedComponents: [.date]
                        )
                        .datePickerStyle(.graphical)
                        .frame(width: 300)
                        Spacer()
                    }
                }
                
                Section {
                    if (!detailHomework.images.isEmpty){
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(detailHomework.images) { image in
                                    ZStack {
                                        if (image.uiImage() != nil) {
                                            Image(uiImage: image.uiImage()!)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 200, height: 250)
                                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                                .shadow(radius: 10)
                                                .opacity(deletingImageIds.contains(image.id) ? 0 : 1)
                                                .scaleEffect(deletingImageIds.contains(image.id) ? 0.8 : 1.0)
                                                .onTapGesture {
                                                    if !deletingImageIds.contains(image.id) {
                                                        selectedImage = image.uiImage()
                                                    }
                                                }
                                                .onLongPressGesture {
                                                    if !deletingImageIds.contains(image.id) {
                                                        selectedImageForActions = image.uiImage()
                                                        showingImageActions = true
                                                    }
                                                }
                                                .actionSheet(isPresented: $showingImageActions) {
                                                    ActionSheet(
                                                        title: Text("Image Options"),
                                                        buttons: [
                                                            .default(Text("Open")) {
                                                                selectedImage = selectedImageForActions
                                                            },
                                                            .default(Text("Save to Library")) {
                                                                if let image = selectedImageForActions {
                                                                    saveImageToLibrary(image)
                                                                }
                                                            },
                                                            .destructive(Text("Delete")) {
                                                                if let imageToDelete = selectedImageForActions {
                                                                    deleteSpecificImageAnimated(imageToDelete)
                                                                }
                                                            },
                                                            .cancel {
                                                                selectedImageForActions = nil
                                                            }
                                                        ]
                                                    )
                                                }
                                        } else {
                                            Image(systemName: "exclamationmark.triangle")
                                                .font(.largeTitle)
                                                .foregroundStyle(.gray)
                                                .frame(width: 200, height: 250)
                                                .opacity(deletingImageIds.contains(image.id) ? 0 : 1)
                                                .scaleEffect(deletingImageIds.contains(image.id) ? 0.8 : 1.0)
                                        }
                                    }
                                    .transition(.asymmetric(
                                        insertion: .scale.combined(with: .opacity),
                                        removal: .scale.combined(with: .opacity).combined(with: .move(edge: .trailing))
                                    ))
                                }
                                
                                // Add button to add more images
                                Menu {
                                    Button("Capture Photo") {
                                        showingCamera = true
                                    }
                                    
                                    Button("Select from Library") {
                                        showingImagePicker = true
                                    }
                                    
                                    if VNDocumentCameraViewController.isSupported {
                                        Button("Scan Document") {
                                            showingDocumentScanner = true
                                        }
                                    }
                                } label: {
                                    Image(systemName: "plus")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)
                                        .frame(width: 200, height: 250)
                                        .clipShape(RoundedRectangle(cornerRadius: 15))
                                }
                            }
                            .padding(.horizontal)
                            .animation(.easeInOut(duration: 0.3), value: detailHomework.images.map { $0.id })
                            .animation(.easeInOut(duration: 0.3), value: deletingImageIds)
                        }
                    } else {
                        HStack {
                            Spacer()
                            
                            VStack {
                                Spacer()
                                
                                Image(systemName: "photo.badge.exclamationmark")
                                    .font(.title)
                                
                                Text("No images yet!")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                
                                Menu {
                                    Button("Capture Photo") {
                                        showingCamera = true
                                    }
                                    
                                    Button("Select from Library") {
                                        showingImagePicker = true
                                    }
                                    
                                    if VNDocumentCameraViewController.isSupported {
                                        Button("Scan Document") {
                                            showingDocumentScanner = true
                                        }
                                    }
                                } label: {
                                    Text("Add one now")
                                        .font(.callout)
                                }

                                Spacer()
                            }
                            
                            Spacer()
                        }
                        .foregroundStyle(.gray)
                    }
                }
                .frame(height: 300)
            }
            .onChange(of: selectedImage, { oldValue, newValue in
                if newValue != nil {
                    showingImageViewer = true
                }
            })
            .onChange(of: selectedPhotoPickerItem) { oldValue, newValue in
                Task {
                    if let newValue = newValue {
                        await loadSelectedPhoto(from: newValue)
                    }
                }
            }
            .fullScreenCover(isPresented: $showingImageViewer, onDismiss: { selectedImage = nil }) {
                if let img = selectedImage {
                    ImageDisplayView(image: img)
                }
            }
            .fullScreenCover(isPresented: $showingCamera) {
                CameraView { capturedImage in
                    addImageToHomework(capturedImage)
                    showingCamera = false
                }
            }
            .fullScreenCover(isPresented: $showingDocumentScanner) {
                DocumentScannerView { scannedImages in
                    for image in scannedImages {
                        addImageToHomework(image)
                    }
                    showingDocumentScanner = false
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                NavigationView {
                    VStack {
                        PhotosPicker(
                            selection: $selectedPhotoPickerItem,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {
                            VStack {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.system(size: 50))
                                    .foregroundColor(.blue)
                                Text("Select Photo")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .navigationTitle("Choose Photo")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Cancel") {
                                showingImagePicker = false
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: 750)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            colorScheme == .light ?
            Color(UIColor.secondarySystemBackground) :
            Color.clear
        )
    }
    
    // MARK: - Helper Functions
    
    private func addImageToHomework(_ image: UIImage) {
        // Create HomeworkImage with the UIImage directly
        let homeworkImage = HomeworkImage(image: image)
        detailHomework.images.append(homeworkImage)
        
        // Save to model context if not in creation view
        if !creationView {
            try? modelContext.save()
        }
    }
    
    private func loadSelectedPhoto(from item: PhotosPickerItem) async {
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                if let image = UIImage(data: data) {
                    await MainActor.run {
                        addImageToHomework(image)
                        selectedPhotoPickerItem = nil // Reset the picker
                        showingImagePicker = false // Dismiss the sheet
                    }
                    print("Successfully loaded photo from library")
                } else {
                    print("Failed to create UIImage from data")
                }
            } else {
                print("Failed to load data from PhotosPickerItem")
            }
        } catch {
            print("Error loading photo: \(error.localizedDescription)")
        }
    }
    
    private func deleteImages(offsets: IndexSet) {
        detailHomework.images.remove(atOffsets: offsets)
        if !creationView {
            try? modelContext.save()
        }
    }
    
    private func saveImageToLibrary(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
    
    private func deleteSpecificImage(_ imageToDelete: UIImage) {
        // Find and remove the specific image
        detailHomework.images.removeAll { homeworkImage in
            // Compare the images by converting to data and comparing
            guard let img1Data = homeworkImage.uiImage()?.pngData(),
                  let img2Data = imageToDelete.pngData() else {
                return false
            }
            return img1Data == img2Data
        }
        
        if !creationView {
            try? modelContext.save()
        }
        
        selectedImageForActions = nil
    }
    
    private func deleteSpecificImageAnimated(_ imageToDelete: UIImage) {
        // Find the image to delete and get its ID
        guard let imageToDeleteObj = detailHomework.images.first(where: { homeworkImage in
            guard let img1Data = homeworkImage.uiImage()?.pngData(),
                  let img2Data = imageToDelete.pngData() else {
                return false
            }
            return img1Data == img2Data
        }) else { return }
        
        // Add to deleting set to trigger animation
        withAnimation(.easeInOut(duration: 0.3)) {
            deletingImageIds.insert(imageToDeleteObj.id)
        }
        
        // After animation completes, actually remove the image
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.2)) {
                detailHomework.images.removeAll { $0.id == imageToDeleteObj.id }
                deletingImageIds.remove(imageToDeleteObj.id)
            }
            
            if !creationView {
                try? modelContext.save()
            }
        }
        
        selectedImageForActions = nil
    }
}

// MARK: - Camera View

struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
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
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.onImageCaptured(editedImage)
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.onImageCaptured(originalImage)
            }
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - Document Scanner View

@available(iOS 16.0, *)
struct DocumentScannerView: UIViewControllerRepresentable {
    let onDocumentsScanned: ([UIImage]) -> Void
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let parent: DocumentScannerView
        
        init(_ parent: DocumentScannerView) {
            self.parent = parent
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            var scannedImages: [UIImage] = []
            
            for pageIndex in 0..<scan.pageCount {
                let scannedImage = scan.imageOfPage(at: pageIndex)
                scannedImages.append(scannedImage)
            }
            
            parent.onDocumentsScanned(scannedImages)
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            print("Document scanning failed: \(error.localizedDescription)")
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            controller.dismiss(animated: true)
        }

    }
}

// MARK: - Image Display View

struct ImageDisplayView: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0

    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    @State private var angle = Angle(degrees: 0)
    @State private var lastAngle = Angle(degrees: 0)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 25))
                            .shadow(radius: 20)
                            .scaleEffect(scale)
                            .rotationEffect(angle)
                            .offset(offset)
                            .gesture(
                                SimultaneousGesture(
                                    SimultaneousGesture(
                                        MagnificationGesture()
                                            .onChanged { value in
                                                scale = max(0.5, lastScale * value)
                                            }
                                            .onEnded { _ in
                                                lastScale = scale
                                            },
                                        RotationGesture()
                                            .onChanged { value in
                                                angle = lastAngle + value
                                            }
                                            .onEnded { _ in
                                                lastAngle = angle
                                            }
                                    ),
                                    DragGesture()
                                        .onChanged { value in
                                            offset = CGSize(
                                                width: lastOffset.width + value.translation.width,
                                                height: lastOffset.height + value.translation.height
                                            )
                                        }
                                        .onEnded { _ in
                                            lastOffset = offset
                                        }
                                )
                            )
            
            HStack {
                Spacer()
                
                VStack {
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "x.circle.fill")
                            .foregroundStyle(.regularMaterial)
                            .font(.system(size: 35, weight: .bold))
                    }
                    .padding(30)
                    
                    Spacer()
                }
            }
            
        }
    }
}
