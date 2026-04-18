//
//  IconGeneratorView.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import SwiftUI

// View to generate and preview app icons
struct IconGeneratorView: View {
    @State private var generatedIcons: [IconInfo] = []
    @State private var isGenerating = false
    
    struct IconInfo: Identifiable {
        let id = UUID()
        let name: String
        let size: CGSize
        let image: UIImage
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Générateur d'Icônes")
                        .font(.title)
                        .bold()
                        .padding()
                    
                    if generatedIcons.isEmpty {
                        Button {
                            generateIcons()
                        } label: {
                            Label("Générer les icônes", systemImage: "photo.badge.plus")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue)
                                .cornerRadius(12)
                        }
                        .padding()
                        .disabled(isGenerating)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 20) {
                            ForEach(generatedIcons) { iconInfo in
                                VStack {
                                    Image(uiImage: iconInfo.image)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 80, height: 80)
                                        .cornerRadius(12)
                                        .shadow(radius: 3)
                                    
                                    Text("\(Int(iconInfo.size.width))x\(Int(iconInfo.size.height))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding()
                        
                        Button {
                            saveIconsToAssets()
                        } label: {
                            Label("Sauvegarder dans Assets", systemImage: "square.and.arrow.down")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                        .padding()
                    }
                    
                    if isGenerating {
                        ProgressView("Génération en cours...")
                            .padding()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func generateIcons() {
        isGenerating = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let sizes: [(size: CGFloat, scale: CGFloat)] = [
                (20, 2), (20, 3),
                (29, 2), (29, 3),
                (40, 2), (40, 3),
                (60, 2), (60, 3),
                (76, 1), (76, 2),
                (83.5, 2),
                (1024, 1)
            ]
            
            var icons: [IconInfo] = []
            
            for (size, scale) in sizes {
                let actualSize = CGSize(width: size * scale, height: size * scale)
                if let image = IconGenerator.generateAppIcon(size: actualSize) {
                    let iconInfo = IconInfo(
                        name: "AppIcon-\(Int(size))@\(Int(scale))x",
                        size: actualSize,
                        image: image
                    )
                    icons.append(iconInfo)
                }
            }
            
            DispatchQueue.main.async {
                self.generatedIcons = icons
                self.isGenerating = false
            }
        }
    }
    
    private func saveIconsToAssets() {
        // Save icons to a temporary directory
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcons")
        
        do {
            try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
            
            for iconInfo in generatedIcons {
                let fileURL = tempDir.appendingPathComponent("\(iconInfo.name).png")
                if let data = iconInfo.image.pngData() {
                    try data.write(to: fileURL)
                }
            }
            
            print("✅ Icons saved to: \(tempDir.path)")
            
            // Show alert or notification
            let alert = UIAlertController(
                title: "Icônes générées",
                message: "Les icônes ont été sauvegardées dans:\n\(tempDir.path)\n\nCopiez-les manuellement dans Assets.xcassets/AppIcon.appiconset",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(alert, animated: true)
            }
            
        } catch {
            print("❌ Error saving icons: \(error)")
        }
    }
}

#Preview {
    IconGeneratorView()
}
