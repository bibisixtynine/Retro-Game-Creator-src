//
//  GenerateIcons.swift
//  Retro Game Creator
//
//  Script to generate app icons
//

import UIKit
import Foundation

// This script generates all app icons programmatically
class IconGenerationScript {
    static func run() {
        print("🎨 Generating app icons...")
        
        // Define all required icon sizes for iOS
        let iconSizes: [(size: CGFloat, scale: CGFloat, idiom: String)] = [
            // iPhone Notification
            (20, 2, "iphone"),
            (20, 3, "iphone"),
            
            // iPhone Settings
            (29, 2, "iphone"),
            (29, 3, "iphone"),
            
            // iPhone Spotlight
            (40, 2, "iphone"),
            (40, 3, "iphone"),
            
            // iPhone App
            (60, 2, "iphone"),
            (60, 3, "iphone"),
            
            // iPad Notifications
            (20, 1, "ipad"),
            (20, 2, "ipad"),
            
            // iPad Settings
            (29, 1, "ipad"),
            (29, 2, "ipad"),
            
            // iPad Spotlight
            (40, 1, "ipad"),
            (40, 2, "ipad"),
            
            // iPad App
            (76, 1, "ipad"),
            (76, 2, "ipad"),
            (83.5, 2, "ipad"),
            
            // App Store
            (1024, 1, "ios-marketing")
        ]
        
        var generatedCount = 0
        
        for (size, scale, idiom) in iconSizes {
            let actualSize = CGSize(width: size * scale, height: size * scale)
            if let icon = IconGenerator.generateAppIcon(size: actualSize) {
                let filename = "AppIcon-\(Int(size))@\(Int(scale))x"
                print("✅ Generated: \(filename) (\(Int(actualSize.width))x\(Int(actualSize.height)))")
                generatedCount += 1
                
                // In a real scenario, you would save these to the Assets catalog
                // For now, we'll just validate they were created
            }
        }
        
        print("🎉 Successfully generated \(generatedCount) app icons!")
        print("📝 To use these icons, they need to be added to Assets.xcassets/AppIcon.appiconset")
    }
}

// Helper to create the Contents.json for AppIcon asset
struct AppIconContentsJSON {
    static func generate() -> String {
        return """
        {
          "images" : [
            {
              "filename" : "AppIcon-20@2x.png",
              "idiom" : "iphone",
              "scale" : "2x",
              "size" : "20x20"
            },
            {
              "filename" : "AppIcon-20@3x.png",
              "idiom" : "iphone",
              "scale" : "3x",
              "size" : "20x20"
            },
            {
              "filename" : "AppIcon-29@2x.png",
              "idiom" : "iphone",
              "scale" : "2x",
              "size" : "29x29"
            },
            {
              "filename" : "AppIcon-29@3x.png",
              "idiom" : "iphone",
              "scale" : "3x",
              "size" : "29x29"
            },
            {
              "filename" : "AppIcon-40@2x.png",
              "idiom" : "iphone",
              "scale" : "2x",
              "size" : "40x40"
            },
            {
              "filename" : "AppIcon-40@3x.png",
              "idiom" : "iphone",
              "scale" : "3x",
              "size" : "40x40"
            },
            {
              "filename" : "AppIcon-60@2x.png",
              "idiom" : "iphone",
              "scale" : "2x",
              "size" : "60x60"
            },
            {
              "filename" : "AppIcon-60@3x.png",
              "idiom" : "iphone",
              "scale" : "3x",
              "size" : "60x60"
            },
            {
              "filename" : "AppIcon-20@1x.png",
              "idiom" : "ipad",
              "scale" : "1x",
              "size" : "20x20"
            },
            {
              "filename" : "AppIcon-20@2x-ipad.png",
              "idiom" : "ipad",
              "scale" : "2x",
              "size" : "20x20"
            },
            {
              "filename" : "AppIcon-29@1x.png",
              "idiom" : "ipad",
              "scale" : "1x",
              "size" : "29x29"
            },
            {
              "filename" : "AppIcon-29@2x-ipad.png",
              "idiom" : "ipad",
              "scale" : "2x",
              "size" : "29x29"
            },
            {
              "filename" : "AppIcon-40@1x.png",
              "idiom" : "ipad",
              "scale" : "1x",
              "size" : "40x40"
            },
            {
              "filename" : "AppIcon-40@2x-ipad.png",
              "idiom" : "ipad",
              "scale" : "2x",
              "size" : "40x40"
            },
            {
              "filename" : "AppIcon-76@1x.png",
              "idiom" : "ipad",
              "scale" : "1x",
              "size" : "76x76"
            },
            {
              "filename" : "AppIcon-76@2x.png",
              "idiom" : "ipad",
              "scale" : "2x",
              "size" : "76x76"
            },
            {
              "filename" : "AppIcon-83.5@2x.png",
              "idiom" : "ipad",
              "scale" : "2x",
              "size" : "83.5x83.5"
            },
            {
              "filename" : "AppIcon-1024@1x.png",
              "idiom" : "ios-marketing",
              "scale" : "1x",
              "size" : "1024x1024"
            }
          ],
          "info" : {
            "author" : "xcode",
            "version" : 1
          }
        }
        """
    }
}
