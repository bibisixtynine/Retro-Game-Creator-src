//
//  ContentView.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import SwiftUI
import PhotosUI
import ImagePlayground
import Vision
import UniformTypeIdentifiers

struct GeneratedImage: Identifiable {
    let id = UUID()
    let cgImage: CGImage
    let prompt: String
    let thumbnail: CGImage
}

struct ContentView: View {
    @StateObject private var imageStorage = ImageStorage()
    @State private var gridSize: Int = 32
    @State private var pixelGrid = PixelGrid(gridSize: 32)
    @State private var prompt: String = ""
    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var originalGeneratedImage: CGImage?
    @State private var selectedImageId: UUID?
    @State private var sidebarWidth: CGFloat = 250
    @State private var isDraggingSidebar = false
    @State private var selectedImages: Set<UUID> = []
    @State private var isSelectionMode = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @Environment(\.supportsImagePlayground) private var supportsImagePlayground
    
    // Folder navigation
    @State private var currentFolderId: UUID?
    
    // Dialogs
    @State private var showNewFolderAlert = false
    @State private var newFolderName = ""
    @State private var showRenameFolderAlert = false
    @State private var renameFolderId: UUID?
    @State private var renameFolderName = ""
    @State private var showMoveSheet = false
    @State private var showTagSheet = false
    @State private var tagTargetImageId: UUID?
    @State private var newTagName = ""
    @State private var newTagColor = "FF6B6B"
    @State private var showFileExporter = false
    @State private var exportPNGData: Data?
    
    private var currentImages: [StoredImage] {
        imageStorage.imagesInFolder(currentFolderId)
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Left sidebar
            if !imageStorage.images.isEmpty || !imageStorage.folders.isEmpty {
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        sidebarToolbar
                        
                        Divider()
                        
                        ScrollView {
                            VStack(alignment: .leading, spacing: 8) {
                                // Folder navigation breadcrumb
                                if currentFolderId != nil {
                                    Button {
                                        currentFolderId = nil
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "chevron.left")
                                            Text("Toutes les images")
                                        }
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.top, 6)
                                }
                                
                                // Folders (only at root)
                                if currentFolderId == nil {
                                    ForEach(imageStorage.folders) { folder in
                                        folderRow(folder)
                                    }
                                }
                                
                                // Images grid
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80, maximum: 120), spacing: 12)], spacing: 12) {
                                    ForEach(currentImages) { storedImage in
                                        imageCell(storedImage)
                                    }
                                }
                                .padding(8)
                            }
                        }
                    }
                    .frame(width: sidebarWidth)
                    .background(Color(uiColor: .systemGroupedBackground))
                    
                    // Resizable handle
                    Rectangle()
                        .fill(isDraggingSidebar ? Color.blue.opacity(0.5) : Color.clear)
                        .frame(width: 8)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    isDraggingSidebar = true
                                    let newWidth = sidebarWidth + value.translation.width
                                    sidebarWidth = min(max(newWidth, 150), 600)
                                }
                                .onEnded { _ in
                                    isDraggingSidebar = false
                                }
                        )
                    
                    Divider()
                }
            }
            
            // Main content area
            VStack(spacing: 0) {
                // Pixel art canvas
                VStack(spacing: 12) {
                    PixelArtCanvas(
                        pixelGrid: pixelGrid,
                        selectedColor: .clear
                    ) { _, _ in }
                    .aspectRatio(1, contentMode: .fit)
                    
                    // Grid size slider
                    HStack(spacing: 12) {
                        Image(systemName: "square.grid.3x3")
                            .foregroundColor(.secondary)
                            .font(.caption)
                        
                        Slider(value: Binding(
                            get: { Double(gridSize) },
                            set: { newValue in
                                let newSize = Int(newValue)
                                if newSize != gridSize {
                                    gridSize = newSize
                                    updateGridSize()
                                }
                            }
                        ), in: 8...512, step: 8)
                        
                        Text("\(gridSize)×\(gridSize)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                            .frame(width: 80, alignment: .trailing)
                        
                        // Share button
                        Button {
                            exportPNGData = pixelGrid.exportAsPNGData()
                            showFileExporter = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(.caption)
                        }
                        .disabled(originalGeneratedImage == nil)
                    }
                    .padding(.horizontal)
                }
                .padding()
                .background(Color(uiColor: .systemBackground))
                
                Divider()
                
                // Chat interface at the bottom
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "wand.and.stars")
                            .foregroundColor(.purple)
                        Text("Créez votre sprite avec l'IA")
                            .font(.headline)
                    }
                    .padding(.top)
                    
                    // Chat input
                    HStack(spacing: 12) {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            if isLoadingPhoto {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .frame(width: 44, height: 44)
                            } else {
                                Image(systemName: "photo.on.rectangle.angled")
                                    .font(.title3)
                                    .frame(width: 44, height: 44)
                            }
                        }
                        .disabled(isGenerating || isLoadingPhoto)
                        .onChange(of: selectedPhotoItem) { _, newItem in
                            Task {
                                await loadPhoto(from: newItem)
                            }
                        }
                        
                        TextField("Ex: robot rouge pixel art, dragon bleu...", text: $prompt)
                            .textFieldStyle(.roundedBorder)
                            .disabled(isGenerating)
                        
                        Button {
                            Task {
                                await generateSprite()
                            }
                        } label: {
                            if isGenerating {
                                ProgressView()
                                    .progressViewStyle(.circular)
                            } else {
                                Image(systemName: "paperplane.fill")
                                    .font(.title3)
                            }
                        }
                        .disabled(prompt.isEmpty || isGenerating)
                        .frame(width: 44, height: 44)
                        .background(prompt.isEmpty || isGenerating ? Color.gray.opacity(0.3) : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(22)
                    }
                    .padding(.horizontal)
                    
                    // Error message
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.bottom)
                .background(Color(uiColor: .systemGroupedBackground))
            }
        }
        .alert("Nouveau dossier", isPresented: $showNewFolderAlert) {
            TextField("Nom du dossier", text: $newFolderName)
            Button("Créer") {
                if !newFolderName.isEmpty {
                    _ = imageStorage.createFolder(name: newFolderName)
                    newFolderName = ""
                }
            }
            Button("Annuler", role: .cancel) { newFolderName = "" }
        }
        .alert("Renommer le dossier", isPresented: $showRenameFolderAlert) {
            TextField("Nouveau nom", text: $renameFolderName)
            Button("Renommer") {
                if let id = renameFolderId, !renameFolderName.isEmpty {
                    imageStorage.renameFolder(id: id, newName: renameFolderName)
                }
                renameFolderName = ""
                renameFolderId = nil
            }
            Button("Annuler", role: .cancel) {
                renameFolderName = ""
                renameFolderId = nil
            }
        }
        .sheet(isPresented: $showMoveSheet) {
            moveToFolderSheet
        }
        .sheet(isPresented: $showTagSheet) {
            tagManagementSheet
        }
        .fileExporter(
            isPresented: $showFileExporter,
            document: PNGDocument(data: exportPNGData),
            contentType: .png,
            defaultFilename: "sprite.png"
        ) { _ in }
    }
    
    // MARK: - Sidebar Toolbar
    
    @ViewBuilder
    private var sidebarToolbar: some View {
        HStack {
            if isSelectionMode {
                Button {
                    isSelectionMode = false
                    selectedImages.removeAll()
                } label: {
                    Text("Annuler")
                        .font(.caption)
                }
                
                Spacer()
                
                // Move selected
                Button {
                    showMoveSheet = true
                } label: {
                    Image(systemName: "folder")
                }
                .disabled(selectedImages.isEmpty)
                .font(.caption)
                
                // Delete selected
                Button(role: .destructive) {
                    imageStorage.deleteImages(ids: selectedImages)
                    if let sel = selectedImageId, selectedImages.contains(sel) {
                        selectedImageId = nil
                        originalGeneratedImage = nil
                        pixelGrid.clear()
                    }
                    selectedImages.removeAll()
                    isSelectionMode = false
                } label: {
                    Image(systemName: "trash")
                    Text("(\(selectedImages.count))")
                }
                .disabled(selectedImages.isEmpty)
                .font(.caption)
            } else {
                Text(currentFolderId == nil ? "Historique" : (imageStorage.folders.first { $0.id == currentFolderId }?.name ?? ""))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                // New folder
                Button {
                    showNewFolderAlert = true
                } label: {
                    Image(systemName: "folder.badge.plus")
                }
                .font(.caption)
                
                // Selection mode
                Button {
                    isSelectionMode = true
                } label: {
                    Image(systemName: "checkmark.circle")
                }
                .font(.caption)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(uiColor: .systemGroupedBackground))
    }
    
    // MARK: - Folder Row
    
    @ViewBuilder
    private func folderRow(_ folder: ImageFolder) -> some View {
        let count = imageStorage.imagesInFolder(folder.id).count
        
        Button {
            currentFolderId = folder.id
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "folder.fill")
                    .foregroundColor(.yellow)
                Text(folder.name)
                    .font(.caption)
                    .foregroundColor(.primary)
                Spacer()
                Text("\(count)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .contextMenu {
            Button {
                renameFolderId = folder.id
                renameFolderName = folder.name
                showRenameFolderAlert = true
            } label: {
                Label("Renommer", systemImage: "pencil")
            }
            Button(role: .destructive) {
                imageStorage.deleteFolder(id: folder.id)
            } label: {
                Label("Supprimer le dossier", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Image Cell
    
    @ViewBuilder
    private func imageCell(_ storedImage: StoredImage) -> some View {
        Button {
            if isSelectionMode {
                if selectedImages.contains(storedImage.id) {
                    selectedImages.remove(storedImage.id)
                } else {
                    selectedImages.insert(storedImage.id)
                }
            } else {
                selectStoredImage(storedImage)
            }
        } label: {
            thumbnailView(for: storedImage)
        }
        .buttonStyle(.plain)
        .contextMenu {
            // Tags
            Button {
                tagTargetImageId = storedImage.id
                showTagSheet = true
            } label: {
                Label("Hashtags", systemImage: "tag")
            }
            
            // Move to folder
            Button {
                selectedImages = [storedImage.id]
                showMoveSheet = true
            } label: {
                Label("Déplacer dans un dossier", systemImage: "folder")
            }
            
            // Share
            Button {
                selectStoredImage(storedImage)
                exportPNGData = pixelGrid.exportAsPNGData()
                showFileExporter = true
            } label: {
                Label("Partager en PNG", systemImage: "square.and.arrow.up")
            }
            
            Divider()
            
            // Delete
            Button(role: .destructive) {
                if selectedImageId == storedImage.id {
                    selectedImageId = nil
                    originalGeneratedImage = nil
                    pixelGrid.clear()
                }
                imageStorage.deleteImages(ids: [storedImage.id])
            } label: {
                Label("Supprimer", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Thumbnail View
    
    @ViewBuilder
    private func thumbnailView(for storedImage: StoredImage) -> some View {
        VStack(spacing: 4) {
            if let thumbnail = imageStorage.dataToCGImage(storedImage.thumbnailData) {
                let isSelected = selectedImageId == storedImage.id
                let isInSelection = selectedImages.contains(storedImage.id)
                let strokeColor = isSelectionMode && isInSelection ? Color.red :
                                  isSelected ? Color.blue : Color.clear
                
                Image(decorative: thumbnail, scale: 1.0)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 80, height: 80)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(strokeColor, lineWidth: 3)
                    )
                    .overlay(
                        Group {
                            if isSelectionMode && isInSelection {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.red)
                                    .background(Circle().fill(Color.white))
                                    .padding(4)
                            }
                        },
                        alignment: .topTrailing
                    )
            }
            
            // Tags display
            let imageTags = imageStorage.tagsForImage(storedImage.id)
            if !imageTags.isEmpty {
                HStack(spacing: 2) {
                    ForEach(imageTags.prefix(3)) { tag in
                        Text("#\(tag.name)")
                            .font(.system(size: 8))
                            .foregroundColor(tag.color)
                            .lineLimit(1)
                    }
                }
                .frame(width: 80)
            }
            
            Text(storedImage.prompt)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 80)
        }
    }
    
    // MARK: - Move to Folder Sheet
    
    @ViewBuilder
    private var moveToFolderSheet: some View {
        NavigationStack {
            List {
                Button {
                    imageStorage.moveImages(ids: selectedImages, toFolder: nil)
                    showMoveSheet = false
                    selectedImages.removeAll()
                    isSelectionMode = false
                } label: {
                    HStack {
                        Image(systemName: "tray")
                        Text("Racine (sans dossier)")
                    }
                }
                
                ForEach(imageStorage.folders) { folder in
                    Button {
                        imageStorage.moveImages(ids: selectedImages, toFolder: folder.id)
                        showMoveSheet = false
                        selectedImages.removeAll()
                        isSelectionMode = false
                    } label: {
                        HStack {
                            Image(systemName: "folder.fill")
                                .foregroundColor(.yellow)
                            Text(folder.name)
                        }
                    }
                }
            }
            .navigationTitle("Déplacer vers")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        showMoveSheet = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - Tag Management Sheet
    
    @ViewBuilder
    private var tagManagementSheet: some View {
        NavigationStack {
            List {
                // Existing tags
                Section("Tags existants") {
                    ForEach(imageStorage.tags) { tag in
                        let isApplied = tagTargetImageId.flatMap { id in
                            imageStorage.images.first { $0.id == id }?.tagIds.contains(tag.id)
                        } ?? false
                        
                        Button {
                            guard let imageId = tagTargetImageId else { return }
                            if isApplied {
                                imageStorage.removeTag(tag.id, fromImage: imageId)
                            } else {
                                imageStorage.addTag(tag.id, toImage: imageId)
                            }
                        } label: {
                            HStack {
                                Circle()
                                    .fill(tag.color)
                                    .frame(width: 12, height: 12)
                                Text("#\(tag.name)")
                                    .foregroundColor(.primary)
                                Spacer()
                                if isApplied {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                imageStorage.deleteTag(id: tag.id)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                    }
                }
                
                // Create new tag
                Section("Nouveau tag") {
                    TextField("Nom du tag", text: $newTagName)
                    
                    HStack(spacing: 8) {
                        ForEach(tagColorOptions, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Circle().stroke(Color.primary, lineWidth: newTagColor == hex ? 2 : 0)
                                )
                                .onTapGesture {
                                    newTagColor = hex
                                }
                        }
                    }
                    
                    Button("Créer le tag") {
                        if !newTagName.isEmpty {
                            let tag = imageStorage.createTag(name: newTagName, colorHex: newTagColor)
                            if let imageId = tagTargetImageId {
                                imageStorage.addTag(tag.id, toImage: imageId)
                            }
                            newTagName = ""
                        }
                    }
                    .disabled(newTagName.isEmpty)
                }
            }
            .navigationTitle("Hashtags")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") {
                        showTagSheet = false
                        tagTargetImageId = nil
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    private var tagColorOptions: [String] {
        ["FF6B6B", "4ECDC4", "45B7D1", "96CEB4", "FFEAA7", "DDA0DD", "FF8C00", "6C5CE7"]
    }
    

    
    // MARK: - Image operations
    
    private func loadPhoto(from item: PhotosPickerItem?) async {
        guard let item else { return }
        
        isLoadingPhoto = true
        errorMessage = nil
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let uiImage = UIImage(data: data),
                  let cgImage = uiImage.cgImage else {
                errorMessage = "Impossible de charger l'image"
                isLoadingPhoto = false
                selectedPhotoItem = nil
                return
            }
            
            let imageId = UUID()
            let promptLabel = "Image importée"
            
            if let foregroundImage = try? await removeBackground(from: cgImage) {
                originalGeneratedImage = foregroundImage
                let thumbnail = try createThumbnail(from: foregroundImage)
                imageStorage.saveImage(
                    cgImage: foregroundImage,
                    thumbnail: thumbnail,
                    prompt: promptLabel,
                    id: imageId,
                    folderId: currentFolderId
                )
                selectedImageId = imageId
                applyImageToGrid(foregroundImage)
            } else {
                originalGeneratedImage = cgImage
                let thumbnail = try createThumbnail(from: cgImage)
                imageStorage.saveImage(
                    cgImage: cgImage,
                    thumbnail: thumbnail,
                    prompt: promptLabel,
                    id: imageId,
                    folderId: currentFolderId
                )
                selectedImageId = imageId
                applyImageToGrid(cgImage)
            }
        } catch {
            errorMessage = "Erreur: \(error.localizedDescription)"
        }
        
        isLoadingPhoto = false
        selectedPhotoItem = nil
    }
    
    private func generateSprite() async {
        guard !prompt.isEmpty else { return }
        
        isGenerating = true
        errorMessage = nil
        
        if !supportsImagePlayground {
            errorMessage = "ImagePlayground nécessite iOS 18.2+, Apple Intelligence et iPhone 15 Pro+"
            isGenerating = false
            return
        }
        
        do {
            let creator = try await ImageCreator()
            let concepts: [ImagePlaygroundConcept] = [
                .text(prompt + " pixel art retro game sprite simple")
            ]
            let imageSequence = creator.images(
                for: concepts,
                style: .illustration,
                limit: 1
            )
            
            for try await createdImage in imageSequence {
                let originalPrompt = prompt
                let imageId = UUID()
                
                if let foregroundImage = try? await removeBackground(from: createdImage.cgImage) {
                    originalGeneratedImage = foregroundImage
                    let thumbnail = try createThumbnail(from: foregroundImage)
                    imageStorage.saveImage(
                        cgImage: foregroundImage,
                        thumbnail: thumbnail,
                        prompt: originalPrompt,
                        id: imageId,
                        folderId: currentFolderId
                    )
                    selectedImageId = imageId
                    applyImageToGrid(foregroundImage)
                } else {
                    originalGeneratedImage = createdImage.cgImage
                    let thumbnail = try createThumbnail(from: createdImage.cgImage)
                    imageStorage.saveImage(
                        cgImage: createdImage.cgImage,
                        thumbnail: thumbnail,
                        prompt: originalPrompt,
                        id: imageId,
                        folderId: currentFolderId
                    )
                    selectedImageId = imageId
                    applyImageToGrid(createdImage.cgImage)
                }
                
                prompt = ""
                break
            }
        } catch {
            errorMessage = "Erreur: \(error.localizedDescription)"
        }
        
        isGenerating = false
    }
    
    private func selectStoredImage(_ storedImage: StoredImage) {
        if let cgImage = imageStorage.dataToCGImage(storedImage.imageData) {
            originalGeneratedImage = cgImage
            selectedImageId = storedImage.id
            applyImageToGrid(cgImage)
        }
    }
    
    private func createThumbnail(from image: CGImage) throws -> CGImage {
        let maxSize: CGFloat = 200
        let width = CGFloat(image.width)
        let height = CGFloat(image.height)
        let scale = min(maxSize / width, maxSize / height)
        
        let ciImage = CIImage(cgImage: image)
        let scaleTransform = CGAffineTransform(scaleX: scale, y: scale)
        let scaledImage = ciImage.transformed(by: scaleTransform)
        
        let context = CIContext()
        guard let thumbnail = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            throw NSError(domain: "Thumbnail", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create thumbnail"])
        }
        
        return thumbnail
    }
    
    private func updateGridSize() {
        pixelGrid = PixelGrid(gridSize: gridSize)
        if let originalImage = originalGeneratedImage {
            applyImageToGrid(originalImage)
        }
    }
    
    private func removeBackground(from image: CGImage) async throws -> CGImage {
        let requestHandler = VNImageRequestHandler(cgImage: image)
        let request = VNGenerateForegroundInstanceMaskRequest()
        try requestHandler.perform([request])
        
        guard let result = request.results?.first else {
            throw NSError(domain: "Vision", code: -1, userInfo: [NSLocalizedDescriptionKey: "No mask generated"])
        }
        
        let allInstances = result.allInstances
        let maskBuffer = try result.generateMask(forInstances: allInstances)
        return try applyMask(maskBuffer, to: image)
    }
    
    private func applyMask(_ maskBuffer: CVPixelBuffer, to image: CGImage) throws -> CGImage {
        let ciImage = CIImage(cgImage: image)
        let maskCIImage = CIImage(cvPixelBuffer: maskBuffer)
        
        let scaleX = ciImage.extent.width / maskCIImage.extent.width
        let scaleY = ciImage.extent.height / maskCIImage.extent.height
        let scaledMask = maskCIImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        
        guard let blendFilter = CIFilter(name: "CIBlendWithMask") else {
            throw NSError(domain: "CoreImage", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create blend filter"])
        }
        
        blendFilter.setValue(ciImage, forKey: kCIInputImageKey)
        blendFilter.setValue(CIImage.empty(), forKey: kCIInputBackgroundImageKey)
        blendFilter.setValue(scaledMask, forKey: kCIInputMaskImageKey)
        
        guard let outputImage = blendFilter.outputImage else {
            throw NSError(domain: "CoreImage", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to apply mask"])
        }
        
        let context = CIContext()
        guard let cgImage = context.createCGImage(outputImage, from: ciImage.extent) else {
            throw NSError(domain: "CoreImage", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to create CGImage"])
        }
        
        return cgImage
    }
    
    private func applyImageToGrid(_ cgImage: CGImage) {
        applyImageToTempGrid(cgImage, grid: pixelGrid)
    }
    
    private func applyImageToTempGrid(_ cgImage: CGImage, grid: PixelGrid) {
        let width = cgImage.width
        let height = cgImage.height
        let size = grid.gridSize
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8
        
        var pixelData = [UInt8](repeating: 0, count: width * height * bytesPerPixel)
        
        guard let context = CGContext(
            data: &pixelData,
            width: width,
            height: height,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return }
        
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        grid.clear()
        
        for row in 0..<size {
            for col in 0..<size {
                let srcX = Int(Double(col) / Double(size) * Double(width))
                let srcY = Int(Double(row) / Double(size) * Double(height))
                
                let offset = (srcY * width + srcX) * bytesPerPixel
                
                guard offset + 3 < pixelData.count else { continue }
                
                let red = Double(pixelData[offset]) / 255.0
                let green = Double(pixelData[offset + 1]) / 255.0
                let blue = Double(pixelData[offset + 2]) / 255.0
                let alpha = Double(pixelData[offset + 3]) / 255.0
                
                if alpha > 0.1 {
                    let color = Color(red: red, green: green, blue: blue, opacity: alpha)
                    grid.setPixel(row: row, col: col, color: color)
                }
            }
        }
    }
}

// MARK: - PNG Document for fileExporter

struct PNGDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.png] }
    
    let data: Data
    
    init(data: Data?) {
        self.data = data ?? Data()
    }
    
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

#Preview {
    ContentView()
}

