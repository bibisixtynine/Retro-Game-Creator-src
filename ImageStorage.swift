//
//  ImageStorage.swift
//  Retro Game Creator
//
//  Created by Claude on 07/03/2026.
//

import Foundation
import SwiftUI
import Combine

// Tag coloré pour les images
struct ImageTag: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var colorHex: String
    
    init(id: UUID = UUID(), name: String, colorHex: String) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
    
    var color: Color {
        Color(hex: colorHex)
    }
}

// Dossier pour organiser les images
struct ImageFolder: Codable, Identifiable {
    let id: UUID
    var name: String
    let createdAt: Date
    
    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
        self.createdAt = Date()
    }
}

// Structure pour stocker les données d'image de manière codable
struct StoredImage: Codable, Identifiable {
    let id: UUID
    let prompt: String
    let imageData: Data
    let thumbnailData: Data
    let createdAt: Date
    var folderId: UUID?
    var tagIds: [UUID]
    
    init(id: UUID, prompt: String, imageData: Data, thumbnailData: Data, createdAt: Date, folderId: UUID? = nil, tagIds: [UUID] = []) {
        self.id = id
        self.prompt = prompt
        self.imageData = imageData
        self.thumbnailData = thumbnailData
        self.createdAt = createdAt
        self.folderId = folderId
        self.tagIds = tagIds
    }
    
    // Décodage rétrocompatible : les anciennes images n'ont pas folderId/tagIds
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        prompt = try container.decode(String.self, forKey: .prompt)
        imageData = try container.decode(Data.self, forKey: .imageData)
        thumbnailData = try container.decode(Data.self, forKey: .thumbnailData)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        folderId = try container.decodeIfPresent(UUID.self, forKey: .folderId)
        tagIds = (try? container.decode([UUID].self, forKey: .tagIds)) ?? []
    }
}

@MainActor
class ImageStorage: ObservableObject {
    @Published var images: [StoredImage] = []
    @Published var folders: [ImageFolder] = []
    @Published var tags: [ImageTag] = []
    
    private let fileManager = FileManager.default
    private var imagesURL: URL {
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documentDirectory.appendingPathComponent("savedImages.json")
    }
    private var foldersURL: URL {
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documentDirectory.appendingPathComponent("imageFolders.json")
    }
    private var tagsURL: URL {
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documentDirectory.appendingPathComponent("imageTags.json")
    }
    
    init() {
        loadImages()
        loadFolders()
        loadTags()
    }
    
    // MARK: - Images
    
    func saveImage(cgImage: CGImage, thumbnail: CGImage, prompt: String, id: UUID, folderId: UUID? = nil) {
        guard let imageData = cgImageToData(cgImage),
              let thumbnailData = cgImageToData(thumbnail) else {
            return
        }
        
        let storedImage = StoredImage(
            id: id,
            prompt: prompt,
            imageData: imageData,
            thumbnailData: thumbnailData,
            createdAt: Date(),
            folderId: folderId
        )
        
        images.insert(storedImage, at: 0)
        saveImages()
    }
    
    func deleteImages(ids: Set<UUID>) {
        images.removeAll { ids.contains($0.id) }
        saveImages()
    }
    
    func moveImages(ids: Set<UUID>, toFolder folderId: UUID?) {
        for i in images.indices {
            if ids.contains(images[i].id) {
                images[i] = StoredImage(
                    id: images[i].id,
                    prompt: images[i].prompt,
                    imageData: images[i].imageData,
                    thumbnailData: images[i].thumbnailData,
                    createdAt: images[i].createdAt,
                    folderId: folderId,
                    tagIds: images[i].tagIds
                )
            }
        }
        saveImages()
    }
    
    func addTag(_ tagId: UUID, toImage imageId: UUID) {
        guard let index = images.firstIndex(where: { $0.id == imageId }) else { return }
        var tagIds = images[index].tagIds
        if !tagIds.contains(tagId) {
            tagIds.append(tagId)
            images[index] = StoredImage(
                id: images[index].id,
                prompt: images[index].prompt,
                imageData: images[index].imageData,
                thumbnailData: images[index].thumbnailData,
                createdAt: images[index].createdAt,
                folderId: images[index].folderId,
                tagIds: tagIds
            )
            saveImages()
        }
    }
    
    func removeTag(_ tagId: UUID, fromImage imageId: UUID) {
        guard let index = images.firstIndex(where: { $0.id == imageId }) else { return }
        var tagIds = images[index].tagIds
        tagIds.removeAll { $0 == tagId }
        images[index] = StoredImage(
            id: images[index].id,
            prompt: images[index].prompt,
            imageData: images[index].imageData,
            thumbnailData: images[index].thumbnailData,
            createdAt: images[index].createdAt,
            folderId: images[index].folderId,
            tagIds: tagIds
        )
        saveImages()
    }
    
    func imagesInFolder(_ folderId: UUID?) -> [StoredImage] {
        images.filter { $0.folderId == folderId }
    }
    
    // MARK: - Folders
    
    func createFolder(name: String) -> ImageFolder {
        let folder = ImageFolder(name: name)
        folders.append(folder)
        saveFolders()
        return folder
    }
    
    func renameFolder(id: UUID, newName: String) {
        guard let index = folders.firstIndex(where: { $0.id == id }) else { return }
        folders[index] = ImageFolder(id: folders[index].id, name: newName)
        saveFolders()
    }
    
    func deleteFolder(id: UUID) {
        // Move images back to root
        moveImages(ids: Set(images.filter { $0.folderId == id }.map(\.id)), toFolder: nil)
        folders.removeAll { $0.id == id }
        saveFolders()
    }
    
    // MARK: - Tags
    
    func createTag(name: String, colorHex: String) -> ImageTag {
        let tag = ImageTag(name: name, colorHex: colorHex)
        tags.append(tag)
        saveTags()
        return tag
    }
    
    func deleteTag(id: UUID) {
        // Remove tag from all images
        for i in images.indices {
            var tagIds = images[i].tagIds
            if tagIds.contains(id) {
                tagIds.removeAll { $0 == id }
                images[i] = StoredImage(
                    id: images[i].id,
                    prompt: images[i].prompt,
                    imageData: images[i].imageData,
                    thumbnailData: images[i].thumbnailData,
                    createdAt: images[i].createdAt,
                    folderId: images[i].folderId,
                    tagIds: tagIds
                )
            }
        }
        tags.removeAll { $0.id == id }
        saveTags()
        saveImages()
    }
    
    func tagsForImage(_ imageId: UUID) -> [ImageTag] {
        guard let image = images.first(where: { $0.id == imageId }) else { return [] }
        return image.tagIds.compactMap { tagId in tags.first { $0.id == tagId } }
    }
    
    // MARK: - Conversion
    
    private func cgImageToData(_ cgImage: CGImage) -> Data? {
        let uiImage = UIImage(cgImage: cgImage)
        return uiImage.pngData()
    }
    
    func dataToCGImage(_ data: Data) -> CGImage? {
        guard let uiImage = UIImage(data: data) else { return nil }
        return uiImage.cgImage
    }
    
    // MARK: - Persistence
    
    private func saveImages() {
        do {
            let data = try JSONEncoder().encode(images)
            try data.write(to: imagesURL, options: [.atomic])
        } catch {
            print("Error saving images: \(error.localizedDescription)")
        }
    }
    
    private func loadImages() {
        guard fileManager.fileExists(atPath: imagesURL.path) else {
            migrateFromUserDefaults()
            return
        }
        do {
            let data = try Data(contentsOf: imagesURL)
            let decoded = try JSONDecoder().decode([StoredImage].self, from: data)
            if !decoded.isEmpty {
                images = decoded
            } else {
                // Le fichier est vide, tenter la migration depuis UserDefaults
                migrateFromUserDefaults()
            }
        } catch {
            print("Error loading images: \(error)")
            // Ne pas écraser avec un tableau vide, tenter UserDefaults en fallback
            migrateFromUserDefaults()
        }
    }
    
    private func saveFolders() {
        do {
            let data = try JSONEncoder().encode(folders)
            try data.write(to: foldersURL, options: [.atomic])
        } catch {
            print("Error saving folders: \(error.localizedDescription)")
        }
    }
    
    private func loadFolders() {
        guard fileManager.fileExists(atPath: foldersURL.path) else { return }
        do {
            let data = try Data(contentsOf: foldersURL)
            folders = try JSONDecoder().decode([ImageFolder].self, from: data)
        } catch {
            print("Error loading folders: \(error.localizedDescription)")
            folders = []
        }
    }
    
    private func saveTags() {
        do {
            let data = try JSONEncoder().encode(tags)
            try data.write(to: tagsURL, options: [.atomic])
        } catch {
            print("Error saving tags: \(error.localizedDescription)")
        }
    }
    
    private func loadTags() {
        guard fileManager.fileExists(atPath: tagsURL.path) else { return }
        do {
            let data = try Data(contentsOf: tagsURL)
            tags = try JSONDecoder().decode([ImageTag].self, from: data)
        } catch {
            print("Error loading tags: \(error.localizedDescription)")
            tags = []
        }
    }
    
    private func migrateFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: "savedImages"),
           let decoded = try? JSONDecoder().decode([StoredImage].self, from: data) {
            images = decoded
            saveImages()
            UserDefaults.standard.removeObject(forKey: "savedImages")
        }
        UserDefaults.standard.removeObject(forKey: "imageFolders")
    }
}

// MARK: - Color hex extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        default:
            r = 1; g = 1; b = 1
        }
        self.init(red: r, green: g, blue: b)
    }
}
