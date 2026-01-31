import Cocoa

// Helper function to save image
func saveImage(image: NSImage, name: String) -> Bool {
    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else {
        return false
    }
    let fileURL = URL(fileURLWithPath: "\(name).png")
    do {
        try pngData.write(to: fileURL)
        return true
    } catch {
        print("Error saving \(name): \(error)")
        return false
    }
}

// ---------------------------------------------------------
// GEOMETRY CONSTANTS
// ---------------------------------------------------------
let ARC_RADIUS: CGFloat = 110.0
let HUD_HEIGHT: Int = 120
let HUD_WIDTH: Int = 2600 // Wide enough for iPad Pro / Desktop
let MINER_WIDTH: Int = 300
let MINER_HEIGHT: Int = 220
let MINER_ARC_CENTER_Y: CGFloat = 60.0 // Where the blue arc center is in Miner image

// ---------------------------------------------------------
// 1. TOP HUD (Yellow Bar with Hole)
// ---------------------------------------------------------
func createTopHUD(width: Int = HUD_WIDTH, height: Int = HUD_HEIGHT) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    
    // Full Yellow Bar
    NSColor(displayP3Red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0).setFill()
    NSBezierPath(rect: NSRect(x: 0, y: 0, width: width, height: height)).fill()
    
    // Orange Bottom Border
    NSColor(displayP3Red: 0.8, green: 0.5, blue: 0.0, alpha: 1.0).setFill()
    NSBezierPath(rect: NSRect(x: 0, y: 0, width: width, height: 8)).fill()
    
    // Draw Blue Semi-Circle (Filled area)
    let blueColor = NSColor(displayP3Red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0)
    blueColor.setFill()
    let arc = NSBezierPath()
    let centerX = width / 2
    
    // Semi-circle cutout at bottom
    arc.appendArc(withCenter: NSPoint(x: CGFloat(centerX), y: 0), radius: ARC_RADIUS, startAngle: 0, endAngle: 180)
    arc.fill()
    
    // Optional: Inner shadow/glow to blue arc for depth
    blueColor.withAlphaComponent(0.2).setStroke()
    arc.lineWidth = 10
    arc.stroke()
    
    image.unlockFocus()
    return image
}

// ---------------------------------------------------------
// 2. MINER (With matching Blue Arc)
// ---------------------------------------------------------
func createMiner(width: Int = MINER_WIDTH, height: Int = MINER_HEIGHT) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    
    let centerX = CGFloat(width) / 2
    let arcCenterY = MINER_ARC_CENTER_Y
    
    // --- 1. Blue Semi-Circle (Background) ---
    // Must MATCH TopHUD hole exactly.
    NSColor(displayP3Red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0).setFill() // Dark Blue
    let blueArc = NSBezierPath()
    
    // Draw Arc
    blueArc.move(to: NSPoint(x: centerX - ARC_RADIUS, y: arcCenterY))
    blueArc.line(to: NSPoint(x: centerX + ARC_RADIUS, y: arcCenterY))
    blueArc.appendArc(withCenter: NSPoint(x: centerX, y: arcCenterY), radius: ARC_RADIUS, startAngle: 0, endAngle: 180)
    blueArc.close()
    blueArc.fill()
    
    // --- 2. Miner Character ---
    // Positioning relative to arc
    
    // Body
    NSColor(displayP3Red: 0.6, green: 0.4, blue: 0.2, alpha: 1.0).setFill()
    let body = NSBezierPath()
    body.move(to: NSPoint(x: centerX - 35, y: arcCenterY))
    body.line(to: NSPoint(x: centerX - 35, y: arcCenterY + 60))
    body.line(to: NSPoint(x: centerX + 35, y: arcCenterY + 60))
    body.line(to: NSPoint(x: centerX + 35, y: arcCenterY))
    body.fill()
    
    // Head
    NSColor(displayP3Red: 0.95, green: 0.8, blue: 0.6, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: NSRect(x: centerX - 28, y: arcCenterY + 45, width: 56, height: 60)).fill()
    
    // Beard
    NSColor.white.setFill()
    let beard = NSBezierPath()
    beard.move(to: NSPoint(x: centerX - 28, y: arcCenterY + 60))
    beard.curve(to: NSPoint(x: centerX + 28, y: arcCenterY + 60), controlPoint1: NSPoint(x: centerX - 40, y: arcCenterY + 20), controlPoint2: NSPoint(x: centerX + 40, y: arcCenterY + 20))
    beard.close()
    beard.fill()
    
    // Face Features
    NSColor.black.setFill()
    NSBezierPath(ovalIn: NSRect(x: centerX - 12, y: arcCenterY + 75, width: 6, height: 6)).fill()
    NSBezierPath(ovalIn: NSRect(x: centerX + 6, y: arcCenterY + 75, width: 6, height: 6)).fill()
    // Nose
    NSColor(displayP3Red: 0.9, green: 0.6, blue: 0.4, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: NSRect(x: centerX - 10, y: arcCenterY + 65, width: 20, height: 14)).fill()
    
    // Hat
    NSColor(displayP3Red: 0.4, green: 0.25, blue: 0.1, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: NSRect(x: centerX - 30, y: arcCenterY + 90, width: 60, height: 15)).fill() // Brim
    NSBezierPath(ovalIn: NSRect(x: centerX - 20, y: arcCenterY + 95, width: 40, height: 25)).fill() // Top
    
    // --- 3. Winch (Foreground) ---
    // Legs
    NSColor(white: 0.8, alpha: 1.0).setStroke()
    let legs = NSBezierPath()
    legs.lineWidth = 6
    legs.move(to: NSPoint(x: centerX - 45, y: arcCenterY - 30))
    legs.line(to: NSPoint(x: centerX - 35, y: arcCenterY + 20))
    legs.move(to: NSPoint(x: centerX + 45, y: arcCenterY - 30))
    legs.line(to: NSPoint(x: centerX + 35, y: arcCenterY + 20))
    legs.stroke()

    // Drum
    NSColor(displayP3Red: 0.5, green: 0.25, blue: 0.1, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: NSRect(x: centerX - 50, y: arcCenterY - 5, width: 18, height: 55)).fill()
    NSBezierPath(ovalIn: NSRect(x: centerX + 32, y: arcCenterY - 5, width: 18, height: 55)).fill()
    
    NSColor(white: 0.2, alpha: 1.0).setFill()
    NSBezierPath(rect: NSRect(x: centerX - 42, y: arcCenterY, width: 84, height: 45)).fill()
    
    // Wire Texture
    NSColor(white: 0.4, alpha: 1.0).setStroke()
    let wire = NSBezierPath()
    wire.lineWidth = 1.5
    for i in stride(from: Int(arcCenterY), to: Int(arcCenterY + 45), by: 4) {
         wire.move(to: NSPoint(x: centerX - 42, y: CGFloat(i)))
         wire.line(to: NSPoint(x: centerX + 42, y: CGFloat(i)))
    }
    wire.stroke()

    image.unlockFocus()
    return image
}

// ---------------------------------------------------------
// 3. CLAW (3-Prong)
// ---------------------------------------------------------
func createClaw(width: Int = 100, height: Int = 100) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    
    // Dark Metallic Grey
    let color = NSColor(white: 0.25, alpha: 1.0)
    color.setStroke()
    
    let path = NSBezierPath()
    path.lineWidth = 5
    path.lineCapStyle = .round
    path.lineJoinStyle = .round
    
    // Shaft
    path.move(to: NSPoint(x: width/2, y: height-5))
    path.line(to: NSPoint(x: width/2, y: 50))
    
    // Prongs
    path.move(to: NSPoint(x: width/2, y: 50))
    path.line(to: NSPoint(x: 25, y: 25))
    path.line(to: NSPoint(x: 20, y: 10))
    
    path.move(to: NSPoint(x: width/2, y: 50))
    path.line(to: NSPoint(x: 75, y: 25))
    path.line(to: NSPoint(x: 80, y: 10))
    
    path.stroke()
    
    // Ring
    NSColor.gray.setStroke()
    NSBezierPath(ovalIn: NSRect(x: width/2 - 6, y: height - 12, width: 12, height: 12)).stroke()
    
    image.unlockFocus()
    return image
}

// ---------------------------------------------------------
// OTHER ASSETS (Simplified)
// ---------------------------------------------------------
func createGold(width: Int = 120, height: Int = 100) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 30, y: 10))
    path.curve(to: NSPoint(x: 10, y: 50), controlPoint1: NSPoint(x: 20, y: 10), controlPoint2: NSPoint(x: 0, y: 30))
    path.curve(to: NSPoint(x: 30, y: 90), controlPoint1: NSPoint(x: 10, y: 70), controlPoint2: NSPoint(x: 20, y: 95))
    path.curve(to: NSPoint(x: 90, y: 85), controlPoint1: NSPoint(x: 50, y: 100), controlPoint2: NSPoint(x: 70, y: 95))
    path.curve(to: NSPoint(x: 110, y: 40), controlPoint1: NSPoint(x: 100, y: 80), controlPoint2: NSPoint(x: 120, y: 60))
    path.curve(to: NSPoint(x: 80, y: 5), controlPoint1: NSPoint(x: 110, y: 20), controlPoint2: NSPoint(x: 100, y: 0))
    path.curve(to: NSPoint(x: 30, y: 10), controlPoint1: NSPoint(x: 60, y: 0), controlPoint2: NSPoint(x: 40, y: 5))
    path.close()
    let gradient = NSGradient(colors: [NSColor(displayP3Red: 1.0, green: 0.95, blue: 0.2, alpha: 1.0), NSColor(displayP3Red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)])
    gradient?.draw(in: path, angle: -45)
    NSColor(displayP3Red: 0.6, green: 0.3, blue: 0.0, alpha: 1.0).setStroke()
    path.lineWidth = 4
    path.stroke()
    let highlightOval = NSBezierPath(ovalIn: NSRect(x: 30, y: 60, width: 30, height: 20))
    NSColor.white.withAlphaComponent(0.8).setFill()
    highlightOval.fill()
    image.unlockFocus()
    return image
}
func createDiamond(width: Int = 60, height: Int = 60) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
      let path = NSBezierPath()
    path.move(to: NSPoint(x: width/2, y: height-5))
    path.line(to: NSPoint(x: width-5, y: height/2 + 5))
    path.line(to: NSPoint(x: width/2, y: 5))
    path.line(to: NSPoint(x: 5, y: height/2 + 5))
    path.close()
    let gradient = NSGradient(colors: [NSColor(displayP3Red: 0.8, green: 1.0, blue: 1.0, alpha: 1.0), NSColor(displayP3Red: 0.0, green: 0.8, blue: 1.0, alpha: 1.0)])
    gradient?.draw(in: path, angle: -90)
    NSColor.white.setStroke()
    path.lineWidth = 2
    path.stroke()
    image.unlockFocus()
    return image
}
func createMysteryBag() -> NSImage {
    let width = 80
    let height = 90
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    let bagPath = NSBezierPath()
    bagPath.move(to: NSPoint(x: 40, y: 80))
    bagPath.curve(to: NSPoint(x: 10, y: 10), controlPoint1: NSPoint(x: 10, y: 70), controlPoint2: NSPoint(x: 0, y: 30))
    bagPath.curve(to: NSPoint(x: 70, y: 10), controlPoint1: NSPoint(x: 30, y: 0), controlPoint2: NSPoint(x: 50, y: 0))
    bagPath.curve(to: NSPoint(x: 40, y: 80), controlPoint1: NSPoint(x: 80, y: 30), controlPoint2: NSPoint(x: 70, y: 70))
    bagPath.close()
    let topPath = NSBezierPath()
    topPath.move(to: NSPoint(x: 40, y: 80))
    topPath.line(to: NSPoint(x: 30, y: 90))
    topPath.line(to: NSPoint(x: 40, y: 85))
    topPath.line(to: NSPoint(x: 50, y: 90))
    topPath.close()
    let gradient = NSGradient(colors: [NSColor(displayP3Red: 0.9, green: 0.8, blue: 0.6, alpha: 1.0), NSColor(displayP3Red: 0.8, green: 0.7, blue: 0.5, alpha: 1.0)])
    gradient?.draw(in: bagPath, angle: -90)
    gradient?.draw(in: topPath, angle: 90)
    NSColor(displayP3Red: 0.5, green: 0.4, blue: 0.2, alpha: 1.0).setStroke()
    bagPath.lineWidth = 2
    bagPath.stroke()
    topPath.stroke()
    let font = NSFont.boldSystemFont(ofSize: 40)
    let text = "?" as NSString
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.red]
    let textSize = text.size(withAttributes: attrs)
    text.draw(at: NSPoint(x: (CGFloat(width) - textSize.width)/2, y: 20), withAttributes: attrs)
    image.unlockFocus()
    return image
}

func createRock(width: Int = 100, height: Int = 100) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 20, y: 20))
    path.curve(to: NSPoint(x: 10, y: 60), controlPoint1: NSPoint(x: 10, y: 30), controlPoint2: NSPoint(x: 0, y: 50))
    path.curve(to: NSPoint(x: 40, y: 90), controlPoint1: NSPoint(x: 10, y: 80), controlPoint2: NSPoint(x: 20, y: 95))
    path.curve(to: NSPoint(x: 80, y: 80), controlPoint1: NSPoint(x: 60, y: 95), controlPoint2: NSPoint(x: 75, y: 90))
    path.curve(to: NSPoint(x: 95, y: 40), controlPoint1: NSPoint(x: 90, y: 70), controlPoint2: NSPoint(x: 100, y: 60))
    path.curve(to: NSPoint(x: 70, y: 10), controlPoint1: NSPoint(x: 95, y: 20), controlPoint2: NSPoint(x: 90, y: 5))
    path.curve(to: NSPoint(x: 20, y: 20), controlPoint1: NSPoint(x: 50, y: 5), controlPoint2: NSPoint(x: 30, y: 10))
    path.close()
    let gradient = NSGradient(colors: [NSColor(white: 0.6, alpha: 1.0), NSColor(white: 0.45, alpha: 1.0)])
    gradient?.draw(in: path, angle: -90)
    NSColor(white: 0.3, alpha: 1.0).setStroke()
    path.lineWidth = 3
    path.stroke()
    image.unlockFocus()
    return image
}

func createBackground() -> NSImage {
    let width = 1920
    let height = 1080
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    // Ground Only
    let groundRect = NSRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height))
    let groundGradient = NSGradient(colors: [NSColor(displayP3Red: 0.4, green: 0.25, blue: 0.15, alpha: 1.0), NSColor(displayP3Red: 0.25, green: 0.15, blue: 0.1, alpha: 1.0)])
    groundGradient?.draw(in: groundRect, angle: -90)
    image.unlockFocus()
    return image
}


// EXECUTION
_ = saveImage(image: createMiner(), name: "Miner")
_ = saveImage(image: createTopHUD(), name: "TopHUD")
_ = saveImage(image: createClaw(), name: "Claw")
_ = saveImage(image: createGold(width: 120, height: 100), name: "Gold")
_ = saveImage(image: createRock(width: 100, height: 100), name: "Rock")
_ = saveImage(image: createRock(width: 80, height: 80), name: "Rock_2")
_ = saveImage(image: createMysteryBag(), name: "MysteryBag")
_ = saveImage(image: createBackground(), name: "Background")
// ---------------------------------------------------------
// NEW ASSETS (User Request 447)
// ---------------------------------------------------------

func createBone(width: Int = 80, height: Int = 40) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    NSColor(white: 0.9, alpha: 1.0).setFill()
    let path = NSBezierPath()
    // Main shaft
    path.append(NSBezierPath(rect: NSRect(x: 20, y: 15, width: 40, height: 10)))
    // Left knobby ends
    path.append(NSBezierPath(ovalIn: NSRect(x: 10, y: 10, width: 15, height: 15)))
    path.append(NSBezierPath(ovalIn: NSRect(x: 10, y: 20, width: 15, height: 15)))
    // Right knobby ends
    path.append(NSBezierPath(ovalIn: NSRect(x: 55, y: 10, width: 15, height: 15)))
    path.append(NSBezierPath(ovalIn: NSRect(x: 55, y: 20, width: 15, height: 15)))
    path.fill()
    NSColor(white: 0.7, alpha: 1.0).setStroke()
    path.lineWidth = 1
    path.stroke()
    image.unlockFocus()
    return image
}

func createMole(width: Int = 60, height: Int = 50) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    // Body (Brown)
    NSColor(displayP3Red: 0.4, green: 0.3, blue: 0.2, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: NSRect(x: 5, y: 5, width: 50, height: 40)).fill()
    // Nose (Pink)
    NSColor(displayP3Red: 1.0, green: 0.6, blue: 0.6, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: NSRect(x: 45, y: 20, width: 10, height: 10)).fill()
    // Eyes
    NSColor.black.setFill()
    NSBezierPath(ovalIn: NSRect(x: 35, y: 30, width: 5, height: 5)).fill()
    // Hat (Blue?) or just plain
    NSColor(displayP3Red: 0.2, green: 0.2, blue: 0.6, alpha: 1.0).setFill()
    NSBezierPath(rect: NSRect(x: 20, y: 40, width: 20, height: 5)).fill()
    image.unlockFocus()
    return image
}

func createTNT(width: Int = 60, height: Int = 80) -> NSImage {
    let size = NSSize(width: width, height: height)
    let image = NSImage(size: size)
    image.lockFocus()
    // Barrel (Red)
    NSColor(displayP3Red: 0.8, green: 0.1, blue: 0.1, alpha: 1.0).setFill()
    let barrel = NSBezierPath(roundedRect: NSRect(x: 10, y: 10, width: 40, height: 60), xRadius: 2, yRadius: 2)
    barrel.fill()
    // Bands (Black)
    NSColor.black.setFill()
    NSBezierPath(rect: NSRect(x: 10, y: 60, width: 40, height: 5)).fill()
    NSBezierPath(rect: NSRect(x: 10, y: 20, width: 40, height: 5)).fill()
    // Label
    let font = NSFont.boldSystemFont(ofSize: 16)
    let text = "TNT" as NSString
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
    text.draw(at: NSPoint(x: 15, y: 35), withAttributes: attrs)
    // Fuse
    NSColor.white.setStroke()
    let fuse = NSBezierPath()
    fuse.move(to: NSPoint(x: 30, y: 70))
    fuse.curve(to: NSPoint(x: 35, y: 78), controlPoint1: NSPoint(x: 30, y: 75), controlPoint2: NSPoint(x: 35, y: 75))
    fuse.lineWidth = 2
    fuse.stroke()
    image.unlockFocus()
    return image
}

_ = saveImage(image: createDiamond(width: 60, height: 60), name: "Diamond")
_ = saveImage(image: createBone(), name: "Bone")
_ = saveImage(image: createMole(), name: "Mole")
_ = saveImage(image: createTNT(), name: "TNT")

print("Visuals Refined: Geometric Alignment 1:1")
