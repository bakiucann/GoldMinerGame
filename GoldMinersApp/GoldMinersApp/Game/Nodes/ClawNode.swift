//
//  ClawNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SpriteKit

class ClawNode: SKNode {
    
    // --- STATE MACHINE ---
    enum ClawState {
        case idle       // Swinging
        case shooting   // Extending
        case rewinding  // Retracting
    }
    
    // --- PROPERTIES ---
    var state: ClawState = .idle
    private var swingDirection: CGFloat = 1.0 // 1 = Right, -1 = Left
    private var currentLength: CGFloat = 60.0 // Starting length (rope + claw)
    
    // Game Physics Constants
    // Game Physics Constants
    private let SWING_SPEED: CGFloat = 1.0 // Classic swing
    // Game Physics Constants
    private let SHOOT_SPEED: CGFloat = 550.0 // Shooting speed
    private let REWIND_SPEED_EMPTY: CGFloat = 900.0 // Fast return when empty (Classic feel)
    private let REWIND_SPEED_LOADED: CGFloat = 550.0 // Base speed for weight calculation
    private let MAX_LENGTH: CGFloat = 1200.0 // Max reach (will be limited by screen bounds)
    
    // Screen Bounds (set by GameScene)
    var sceneSize: CGSize = CGSize(width: 1920, height: 1080)
    
    // Angle Limits (Radians)
    // 0 is Down (Center).
    // + is Left (CCW), - is Right (CW).
    // Classic limits: Approx +/- 80 degrees.
    private let ANGLE_LEFT_LIMIT: CGFloat = 80.0 * (.pi / 180.0)
    private let ANGLE_RIGHT_LIMIT: CGFloat = -80.0 * (.pi / 180.0)
    
    // Components
    private var clawSprite: SKSpriteNode!
    private var chainNode: SKShapeNode!
    
    // Caught Item
    private var caughtItem: ItemNode?
    
    override init() {
        super.init()
        setupClaw()
        setupChain()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupClaw() {
        // ClawNode (self) is the Pivot Point (Anchor).
        // It rotates. Child (clawSprite) moves down relative to it.
        
        clawSprite = SKSpriteNode(imageNamed: "Claw")
        clawSprite.anchorPoint = CGPoint(x: 0.5, y: 1.0) // Anchor at top center of the image
        clawSprite.setScale(0.3) // Daha da küçült (User feedback: 0.5 hala büyük)
        // Initial Position: Slightly below the pivot
        clawSprite.position = CGPoint(x: 0, y: -currentLength)
        clawSprite.zPosition = 10
        
        // Physics Body
        // Radius balanced to 15 (User feedback: 40 was too easy/close, 8 was too hard)
        clawSprite.physicsBody = SKPhysicsBody(circleOfRadius: 15)
        clawSprite.physicsBody?.isDynamic = true
        clawSprite.physicsBody?.categoryBitMask = PhysicsCategory.claw
        clawSprite.physicsBody?.contactTestBitMask = PhysicsCategory.collectible
        clawSprite.physicsBody?.collisionBitMask = 0
        clawSprite.physicsBody?.affectedByGravity = false
        
        addChild(clawSprite)
        
        // Start angle: 0 (Straight Down)
        self.zRotation = 0
    }
    
    private func setupChain() {
        chainNode = SKShapeNode()
        chainNode.strokeColor = .black
        chainNode.lineWidth = 3.0
        chainNode.zPosition = 9
        addChild(chainNode)
    }
    
    // --- ACTIONS ---
    
    func launch() {
        guard state == .idle else { return }
        state = .shooting
    }
    
    func retractEmpty() {
        // Called when hitting TNT or Obstacle that shouldn't be grabbed
        state = .rewinding
        // Ensure nothing is caught
        caughtItem = nil
    }
    
    func grabItem(_ item: ItemNode) {
        guard state == .shooting else { return }
        
        state = .rewinding
        caughtItem = item
        
        // Physics cleanup
        item.removeAllActions()
        item.physicsBody = nil // Remove physics so it doesn't collide on the way back
        item.removeFromParent()
        
        // Attach to claw visually
        // Add as child of clawSprite so it follows automatically
        clawSprite.addChild(item)
        
        // Position it at the tip of the claw (Visuals aligned: Tip is near -90)
        item.position = CGPoint(x: 0, y: -90)
        item.zRotation = 0
        
        // Correct Scale Issue
        // ClawSprite is scaled (0.3). Child inherits this.
        // To keep item looking same size, we must inverse scale it.
        // NewScale = OldScale / ParentScale
        let parentScale = clawSprite.xScale
        if parentScale != 0 {
             item.setScale(item.xScale / parentScale)
        }
    }
    
    // --- GAME LOOP ---
    
    func update(dt: TimeInterval) {
        switch state {
        case .idle:
            updateIdle(CGFloat(dt))
        case .shooting:
            updateShooting(CGFloat(dt))
        case .rewinding:
            updateRewinding(CGFloat(dt))
        }
        
        updateVisuals()
    }
    
    private func updateIdle(_ dt: CGFloat) {
        // Rotate SELF (The Pivot)
        var newAngle = self.zRotation + (swingDirection * SWING_SPEED * dt)
        
        // Check Limits
        if newAngle >= ANGLE_LEFT_LIMIT {
            newAngle = ANGLE_LEFT_LIMIT
            swingDirection = -1.0 // Go Right (Decrease angle)
        } else if newAngle <= ANGLE_RIGHT_LIMIT {
            newAngle = ANGLE_RIGHT_LIMIT
            swingDirection = 1.0 // Go Left (Increase angle)
        }
        
        self.zRotation = newAngle
    }
    
    private func updateShooting(_ dt: CGFloat) {
        // Move clawSprite DOWN (Negative Y local space)
        currentLength += SHOOT_SPEED * dt
        
        // Check Max Reach
        if currentLength >= MAX_LENGTH {
            retractEmpty()
        }
        
        // Apply position
        clawSprite.position.y = -currentLength
        
        // --- SCREEN BOUNDS CHECK ---
        // clawSprite world position'ı hesapla
        guard let scene = self.scene else { return }
        let worldPos = scene.convert(clawSprite.position, from: self)
        
        let halfWidth = sceneSize.width / 2
        let halfHeight = sceneSize.height / 2
        let margin: CGFloat = 20.0 // Ekran kenarından biraz uzak dur
        
        // Ekran dışına çıktı mı?
        if worldPos.x < -halfWidth + margin || worldPos.x > halfWidth - margin ||
           worldPos.y < -halfHeight + margin {
            retractEmpty()
        }
    }
    
    private func updateRewinding(_ dt: CGFloat) {
        // Calculate Speed
        var speed = REWIND_SPEED_EMPTY
        if let item = caughtItem {
            speed = REWIND_SPEED_LOADED / item.data.weight
        }
        
        // Move clawSprite UP (towards 0)
        currentLength -= speed * dt
        
        if currentLength <= 60.0 {
            currentLength = 60.0
            state = .idle
            
            // Process Item
            if let item = caughtItem {
                item.removeFromParent()
                caughtItem = nil
                // Notify scene of score? (Handled via property observer or delegate ideally)
            }
        }
        
        // Apply position
        clawSprite.position.y = -currentLength
    }
    
    private func updateVisuals() {
        // Draw Rope from (0,0) (Pivot) to clawSprite local position
        let path = CGMutablePath()
        path.move(to: CGPoint.zero)
        path.addLine(to: clawSprite.position)
        chainNode.path = path
    }
}
