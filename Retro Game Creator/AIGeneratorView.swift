//
//  AIGeneratorView.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import SwiftUI
import ImagePlayground

// View for AI-powered sprite generation using ImageCreator
struct AIGeneratorView: View {
    @Binding var pixelGrid: PixelGrid
    @State private var prompt: String = ""
    @State private var isGenerating = false
    @State private var generatedImage: CGImage?
    @State private var errorMessage: String?
    @State private var selectedStyle: ImagePlaygroundStyle = .illustration
    @Environment(\.supportsImagePlayground) private var supportsImagePlayground
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: "wand.and.stars")
                    .foregroundColor(.purple)
                Text("Générateur IA de Sprites")
                    .font(.headline)
            }
            .padding(.bottom, 5)
            
            if supportsImagePlayground {
                // Text input for prompt
                TextField("Décrivez votre sprite (ex: robot pixel art)", text: $prompt)
                    .textFieldStyle(.roundedBorder)
                    .disabled(isGenerating)
                
                // Style picker
                Picker("Style", selection: $selectedStyle) {
                    Text("Illustration").tag(ImagePlaygroundStyle.illustration)
                    Text("Sketch").tag(ImagePlaygroundStyle.sketch)
                }
                .pickerStyle(.segmented)
                
                // Generate button
                Button {
                    Task {
                        await generateSprite()
                    }
                } label: {
                    HStack {
                        if isGenerating {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .scaleEffect(0.8)
                        }
                        Text(isGenerating ? "Génération..." : "Générer le sprite")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(prompt.isEmpty || isGenerating ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(prompt.isEmpty || isGenerating)
                
                // Generated image preview
                if let generatedImage = generatedImage {
                    VStack(spacing: 10) {
                        Text("Aperçu généré")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Image(decorative: generatedImage, scale: 1.0)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 150)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        
                        Button("Appliquer à la grille") {
                            applyToGrid()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                
                // Error message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.top, 5)
                }
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                        .padding(.top)
                    
                    Text("ImagePlayground non disponible")
                        .font(.headline)
                    
                    Text("Cette fonctionnalité nécessite:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Label("iOS 18.2 ou supérieur", systemImage: "iphone")
                        Label("Apple Intelligence activé", systemImage: "brain")
                        Label("iPhone 15 Pro ou supérieur", systemImage: "sparkles")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    
                    Text("Testez sur un appareil compatible ou utilisez le mode dessin manuel ci-dessus.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.top, 5)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(12)
    }
    
    // Generate sprite using ImageCreator
    private func generateSprite() async {
        isGenerating = true
        errorMessage = nil
        generatedImage = nil
        
        do {
            // Create ImageCreator instance
            let creator = try await ImageCreator()
            
            // Create concepts from prompt
            let concepts: [ImagePlaygroundConcept] = [
                .text(prompt + " pixel art retro game sprite")
            ]
            
            // Generate images
            let imageSequence = creator.images(
                for: concepts,
                style: selectedStyle,
                limit: 1
            )
            
            // Get first generated image
            for try await createdImage in imageSequence {
                generatedImage = createdImage.cgImage
                break
            }
            
        } catch {
            errorMessage = "Erreur: \(error.localizedDescription)"
        }
        
        isGenerating = false
    }
    
    // Apply generated image to pixel grid
    private func applyToGrid() {
        guard let cgImage = generatedImage else { return }
        
        let width = cgImage.width
        let height = cgImage.height
        let gridSize = pixelGrid.gridSize
        
        // Create bitmap context to read pixel data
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
        
        // Convert to pixel grid
        pixelGrid.clear()
        
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let srcX = Int(Double(col) / Double(gridSize) * Double(width))
                let srcY = Int(Double(row) / Double(gridSize) * Double(height))
                
                let offset = (srcY * width + srcX) * bytesPerPixel
                
                guard offset + 3 < pixelData.count else { continue }
                
                let red = Double(pixelData[offset]) / 255.0
                let green = Double(pixelData[offset + 1]) / 255.0
                let blue = Double(pixelData[offset + 2]) / 255.0
                let alpha = Double(pixelData[offset + 3]) / 255.0
                
                let color = Color(red: red, green: green, blue: blue, opacity: alpha)
                pixelGrid.setPixel(row: row, col: col, color: color)
            }
        }
    }
}

#Preview {
    @Previewable @State var grid = PixelGrid(gridSize: 16)
    ScrollView {
        VStack(spacing: 20) {
            Text("Preview du générateur IA")
                .font(.title2)
                .bold()
            
            AIGeneratorView(pixelGrid: $grid)
                .padding()
        }
    }
}
