//
//  ColorPalette.swift
//  Retro Game Creator
//
//  Created by Jérôme Binachon on 07/03/2026.
//

import SwiftUI

// Color palette component for pixel art
struct ColorPalette: View {
    @Binding var selectedColor: Color
    
    // Classic retro game color palette
    let colors: [Color] = [
        .clear,
        .black,
        .white,
        .gray,
        Color(red: 0.5, green: 0.5, blue: 0.5),
        Color(red: 0.8, green: 0.2, blue: 0.2), // Red
        Color(red: 0.2, green: 0.8, blue: 0.2), // Green
        Color(red: 0.2, green: 0.2, blue: 0.8), // Blue
        Color(red: 1.0, green: 0.8, blue: 0.0), // Yellow
        Color(red: 1.0, green: 0.4, blue: 0.0), // Orange
        Color(red: 0.6, green: 0.2, blue: 0.8), // Purple
        Color(red: 0.2, green: 0.8, blue: 0.8), // Cyan
        Color(red: 1.0, green: 0.4, blue: 0.8), // Pink
        Color(red: 0.4, green: 0.2, blue: 0.0), // Brown
        Color(red: 0.8, green: 0.6, blue: 0.4), // Tan
        Color(red: 0.0, green: 0.3, blue: 0.0), // Dark Green
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Palette de couleurs")
                .font(.headline)
                .padding(.bottom, 5)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 8), spacing: 8) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    Button {
                        selectedColor = color
                    } label: {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(color)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(selectedColor == color ? Color.blue : Color.gray, lineWidth: selectedColor == color ? 3 : 1)
                            )
                            .overlay(
                                // Show checkered pattern for transparent color
                                color == .clear ?
                                ZStack {
                                    Rectangle()
                                        .fill(.white)
                                    Path { path in
                                        let size: CGFloat = 20
                                        for row in 0..<2 {
                                            for col in 0..<2 where (row + col) % 2 == 0 {
                                                path.addRect(CGRect(x: CGFloat(col) * size / 2, 
                                                                  y: CGFloat(row) * size / 2, 
                                                                  width: size / 2, 
                                                                  height: size / 2))
                                            }
                                        }
                                    }
                                    .fill(.gray.opacity(0.3))
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                : nil
                            )
                            .frame(height: 40)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Custom color picker
            ColorPicker("Couleur personnalisée", selection: $selectedColor)
                .padding(.top, 5)
        }
        .padding()
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(12)
    }
}
