//
//  PixelArtCanvas.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import SwiftUI

// Interactive pixel art canvas with drawing capabilities
struct PixelArtCanvas: View {
    @Bindable var pixelGrid: PixelGrid
    var selectedColor: Color
    var onPixelTap: (Int, Int) -> Void
    
    @State private var dragPosition: CGPoint?
    
    var body: some View {
        GeometryReader { geometry in
            let cellSize = min(geometry.size.width, geometry.size.height) / CGFloat(pixelGrid.gridSize)
            
            Canvas { context, size in
                // Draw grid background
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .color(.white)
                )
                
                // Draw pixels
                for row in 0..<pixelGrid.gridSize {
                    for col in 0..<pixelGrid.gridSize {
                        let color = pixelGrid.getPixel(row: row, col: col)
                        let rect = CGRect(
                            x: CGFloat(col) * cellSize,
                            y: CGFloat(row) * cellSize,
                            width: cellSize,
                            height: cellSize
                        )
                        
                        context.fill(
                            Path(rect),
                            with: .color(color)
                        )
                    }
                }
                
                // Draw grid lines
                for i in 0...pixelGrid.gridSize {
                    let offset = CGFloat(i) * cellSize
                    
                    // Vertical line
                    var verticalPath = Path()
                    verticalPath.move(to: CGPoint(x: offset, y: 0))
                    verticalPath.addLine(to: CGPoint(x: offset, y: size.height))
                    context.stroke(verticalPath, with: .color(.gray.opacity(0.3)), lineWidth: 0.5)
                    
                    // Horizontal line
                    var horizontalPath = Path()
                    horizontalPath.move(to: CGPoint(x: 0, y: offset))
                    horizontalPath.addLine(to: CGPoint(x: size.width, y: offset))
                    context.stroke(horizontalPath, with: .color(.gray.opacity(0.3)), lineWidth: 0.5)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        handleDrag(at: value.location, cellSize: cellSize)
                    }
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .background(Color.white)
        .border(Color.gray, width: 2)
    }
    
    private func handleDrag(at location: CGPoint, cellSize: CGFloat) {
        let col = Int(location.x / cellSize)
        let row = Int(location.y / cellSize)
        
        if col >= 0 && col < pixelGrid.gridSize && row >= 0 && row < pixelGrid.gridSize {
            onPixelTap(row, col)
        }
    }
}
