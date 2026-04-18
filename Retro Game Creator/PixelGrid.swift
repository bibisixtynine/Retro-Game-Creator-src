//
//  PixelGrid.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import SwiftUI

// Model for managing pixel art grid data
@Observable
class PixelGrid {
    var pixels: [[Color]]
    let gridSize: Int
    
    init(gridSize: Int = 32) {
        self.gridSize = gridSize
        self.pixels = Array(repeating: Array(repeating: .clear, count: gridSize), count: gridSize)
    }
    
    // Set pixel color at specific position
    func setPixel(row: Int, col: Int, color: Color) {
        guard row >= 0, row < gridSize, col >= 0, col < gridSize else { return }
        pixels[row][col] = color
    }
    
    // Get pixel color at specific position
    func getPixel(row: Int, col: Int) -> Color {
        guard row >= 0, row < gridSize, col >= 0, col < gridSize else { return .clear }
        return pixels[row][col]
    }
    
    // Clear the entire grid
    func clear() {
        pixels = Array(repeating: Array(repeating: .clear, count: gridSize), count: gridSize)
    }
    
    // Export as UIImage (opaque background)
    func exportAsImage() -> UIImage? {
        let pixelSize: CGFloat = 10
        let size = CGSize(width: CGFloat(gridSize) * pixelSize, height: CGFloat(gridSize) * pixelSize)
        
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            for row in 0..<gridSize {
                for col in 0..<gridSize {
                    let color = pixels[row][col]
                    UIColor(color).setFill()
                    let rect = CGRect(x: CGFloat(col) * pixelSize, 
                                    y: CGFloat(row) * pixelSize, 
                                    width: pixelSize, 
                                    height: pixelSize)
                    context.fill(rect)
                }
            }
        }
    }
    
    // Export as PNG Data with transparency
    func exportAsPNGData() -> Data? {
        let pixelSize: CGFloat = 10
        let width = Int(CGFloat(gridSize) * pixelSize)
        let height = Int(CGFloat(gridSize) * pixelSize)
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        
        // Transparent background by default (no fill)
        
        // Draw each pixel
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let color = pixels[row][col]
                let uiColor = UIColor(color)
                var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
                
                if a > 0.01 {
                    context.setFillColor(red: r, green: g, blue: b, alpha: a)
                    let rect = CGRect(
                        x: CGFloat(col) * pixelSize,
                        y: CGFloat(row) * pixelSize,
                        width: pixelSize,
                        height: pixelSize
                    )
                    context.fill(rect)
                }
            }
        }
        
        guard let cgImage = context.makeImage() else { return nil }
        let uiImage = UIImage(cgImage: cgImage)
        return uiImage.pngData()
    }
}
