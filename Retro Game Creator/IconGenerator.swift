//
//  IconGenerator.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import UIKit

// Utility to generate app icons programmatically
struct IconGenerator {
    
    // Generate pixel art style app icon
    static func generateAppIcon(size: CGSize) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            let ctx = context.cgContext
            
            // Background gradient
            let colors = [
                UIColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1.0).cgColor,
                UIColor(red: 0.1, green: 0.15, blue: 0.3, alpha: 1.0).cgColor
            ]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])!
            ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            
            // Calculate pixel grid size
            let gridSize = 8
            let pixelSize = size.width / CGFloat(gridSize)
            
            // Draw pixel art pattern (game controller icon)
            let pattern: [[Int]] = [
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 2, 2, 2, 2, 1, 0],
                [1, 2, 3, 2, 2, 3, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 1],
                [1, 2, 4, 2, 2, 4, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 1],
                [0, 1, 2, 2, 2, 2, 1, 0],
                [0, 0, 1, 1, 1, 1, 0, 0]
            ]
            
            // Color palette
            let colors_palette: [UIColor] = [
                .clear,
                UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0), // Dark gray
                UIColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1.0), // Red
                UIColor(red: 0.3, green: 0.9, blue: 0.9, alpha: 1.0), // Cyan
                UIColor(red: 0.9, green: 0.9, blue: 0.3, alpha: 1.0)  // Yellow
            ]
            
            // Draw pixels
            for (row, rowData) in pattern.enumerated() {
                for (col, colorIndex) in rowData.enumerated() {
                    if colorIndex > 0 {
                        let color = colors_palette[colorIndex]
                        color.setFill()
                        
                        let rect = CGRect(
                            x: CGFloat(col) * pixelSize,
                            y: CGFloat(row) * pixelSize,
                            width: pixelSize,
                            height: pixelSize
                        )
                        ctx.fill(rect)
                        
                        // Add pixel border for retro effect
                        UIColor.black.withAlphaComponent(0.3).setStroke()
                        ctx.setLineWidth(1)
                        ctx.stroke(rect)
                    }
                }
            }
            
            // Add subtle shine effect on top
            let shineGradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor.white.withAlphaComponent(0.3).cgColor,
                    UIColor.white.withAlphaComponent(0.0).cgColor
                ] as CFArray,
                locations: [0, 0.5]
            )!
            ctx.drawLinearGradient(shineGradient, start: .zero, end: CGPoint(x: 0, y: size.height * 0.5), options: [])
        }
    }
    
    // Generate all required icon sizes
    static func generateAllIcons() -> [String: UIImage] {
        var icons: [String: UIImage] = [:]
        
        // iPhone icon sizes
        let sizes: [(name: String, size: CGFloat, scale: CGFloat)] = [
            ("AppIcon-20x20@2x", 20, 2),
            ("AppIcon-20x20@3x", 20, 3),
            ("AppIcon-29x29@2x", 29, 2),
            ("AppIcon-29x29@3x", 29, 3),
            ("AppIcon-40x40@2x", 40, 2),
            ("AppIcon-40x40@3x", 40, 3),
            ("AppIcon-60x60@2x", 60, 2),
            ("AppIcon-60x60@3x", 60, 3),
            ("AppIcon-1024x1024", 1024, 1) // App Store icon
        ]
        
        for (name, size, scale) in sizes {
            let actualSize = CGSize(width: size * scale, height: size * scale)
            if let icon = generateAppIcon(size: actualSize) {
                icons[name] = icon
            }
        }
        
        return icons
    }
    
    // Save icons to disk for manual addition to Assets
    static func saveIconsToDisk(to directory: URL) throws {
        let icons = generateAllIcons()
        
        for (name, image) in icons {
            let fileURL = directory.appendingPathComponent("\(name).png")
            if let data = image.pngData() {
                try data.write(to: fileURL)
            }
        }
    }
}
