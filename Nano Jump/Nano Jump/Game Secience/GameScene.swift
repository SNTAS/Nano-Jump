import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    
    // Callback
    var gameOverCallback: (() -> Void)?
    
    // MARK: - Değişkenler
    var ball: SKShapeNode!
    var cameraNode: SKCameraNode!
    var backgroundNode: SKNode!
    
    // Fizik kategorileri
    struct PhysicsCategory {
        static let ball: UInt32 = 0x1 << 0
        static let platform: UInt32 = 0x1 << 1
        static let boundary: UInt32 = 0x1 << 2
    }
    
    // Oyun durumu
    var isMovingRight = true
    var score = 0
    var scoreLabel: SKLabelNode!
    var lastPlatformY: CGFloat = 0
    var gameStarted = false
    
    // Ayarlar
    let ballRadius: CGFloat = 20
    let jumpImpulse: CGFloat = 25
    let horizontalSpeed: CGFloat = 300
    
    // MARK: - Lifecycle
    override func didMove(to view: SKView) {
        setupScene()
        setupPhysics()
        setupCamera()
        setupUI()
        setupBackground()
        createBall()
        generateInitialPlatforms()
    }
    
    func setupScene() {
        backgroundColor = UIColor(red: 0.02, green: 0.02, blue: 0.05, alpha: 1)
    }
    
    func setupPhysics() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -20)
        physicsWorld.contactDelegate = self
        physicsWorld.speed = 1.0
    }
    
    func setupCamera() {
        cameraNode = SKCameraNode()
        camera = cameraNode
        addChild(cameraNode)
    }
    
    func setupUI() {
        // Skor Label
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        scoreLabel.fontSize = 40
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: 0, y: 350)
        scoreLabel.text = "0"
        scoreLabel.zPosition = 100
        cameraNode.addChild(scoreLabel)
        
        // Başlangıç yönergesi
        let hintLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        hintLabel.text = "Dokunarak Basla"
        hintLabel.fontSize = 24
        hintLabel.fontColor = UIColor.white.withAlphaComponent(0.7)
        hintLabel.position = CGPoint(x: 0, y: -100)
        hintLabel.name = "hint"
        hintLabel.zPosition = 100
        cameraNode.addChild(hintLabel)
    }
    
    func setupBackground() {
        backgroundNode = SKNode()
        addChild(backgroundNode)
        
        // Yıldızlar
        for _ in 0..<50 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...3))
            star.fillColor = .white
            star.alpha = CGFloat.random(in: 0.3...0.8)
            star.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height * 2)
            )
            backgroundNode.addChild(star)
        }
        
        // Grid çizgileri
        for i in 0..<10 {
            let line = SKShapeNode()
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: CGFloat(i) * 200))
            path.addLine(to: CGPoint(x: size.width, y: CGFloat(i) * 200))
            line.path = path
            line.strokeColor = UIColor.cyan.withAlphaComponent(0.1)
            line.lineWidth = 1
            backgroundNode.addChild(line)
        }
    }
    
    // MARK: - Top Oluşturma
    func createBall() {
        ball = SKShapeNode(circleOfRadius: ballRadius)
        ball.fillColor = UIColor(red: 0, green: 0.9, blue: 1, alpha: 1)
        ball.strokeColor = .white
        ball.lineWidth = 3
        ball.glowWidth = 15
        
        // Fizik gövdesi
        ball.physicsBody = SKPhysicsBody(circleOfRadius: ballRadius)
        ball.physicsBody?.categoryBitMask = PhysicsCategory.ball
        ball.physicsBody?.contactTestBitMask = PhysicsCategory.platform
        ball.physicsBody?.collisionBitMask = PhysicsCategory.platform | PhysicsCategory.boundary
        
        ball.physicsBody?.isDynamic = true
        ball.physicsBody?.allowsRotation = false
        ball.physicsBody?.restitution = 0.0
        ball.physicsBody?.friction = 0.0
        ball.physicsBody?.linearDamping = 0.0
        ball.physicsBody?.angularDamping = 0.0
        
        ball.position = CGPoint(x: size.width/2, y: 200)
        ball.zPosition = 10
        addChild(ball)
        
        // Başlangıç hareketi
        ball.physicsBody?.velocity = CGVector(dx: 0, dy: 100)
    }
    
    // MARK: - Platform Sistemi
    func generateInitialPlatforms() {
        createPlatform(at: CGPoint(x: size.width/2, y: 100), width: 200)
        
        for _ in 1...15 {
            generateNextPlatform()
        }
    }
    
    func createPlatform(at position: CGPoint, width: CGFloat = 120) {
        let platformHeight: CGFloat = 20
        
        let platform = SKShapeNode(rectOf: CGSize(width: width, height: platformHeight), cornerRadius: 10)
        
        let hue = CGFloat(Int(position.y) % 360) / 360.0
        platform.fillColor = UIColor(hue: hue, saturation: 0.8, brightness: 1, alpha: 1)
        platform.strokeColor = .white
        platform.lineWidth = 2
        platform.glowWidth = 8
        platform.position = position
        platform.zPosition = 5
        
        platform.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: width, height: platformHeight))
        platform.physicsBody?.isDynamic = false
        platform.physicsBody?.categoryBitMask = PhysicsCategory.platform
        platform.physicsBody?.friction = 0.0
        
        // Hareketli platform
        if Bool.random() && score > 10 {
            let moveDistance: CGFloat = Bool.random() ? 100 : -100
            let moveAction = SKAction.sequence([
                SKAction.moveBy(x: moveDistance, y: 0, duration: 2),
                SKAction.moveBy(x: -moveDistance, y: 0, duration: 2)
            ])
            platform.run(SKAction.repeatForever(moveAction))
        }
        
        addChild(platform)
        lastPlatformY = position.y
    }
    
    func generateNextPlatform() {
        let gap: CGFloat = 140
        let minX: CGFloat = 80
        let maxX: CGFloat = size.width - 80
        
        let randomX = CGFloat.random(in: minX...maxX)
        let newY = lastPlatformY + gap
        
        let width = max(80, 140 - CGFloat(score) * 0.5)
        
        createPlatform(at: CGPoint(x: randomX, y: newY), width: width)
    }
    
    // MARK: - Kontroller
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !gameStarted {
            gameStarted = true
            physicsWorld.gravity = CGVector(dx: 0, dy: -15)
            childNode(withName: "//hint")?.removeFromParent()
        }
        
        jump()
    }
    
    func jump() {
        isMovingRight.toggle()
        
        let dx = isMovingRight ? horizontalSpeed : -horizontalSpeed
        
        // DİKEY ZIPLAMA
        ball.physicsBody?.velocity.dy = 0
        ball.physicsBody?.applyImpulse(CGVector(dx: 0, dy: jumpImpulse))
        
        ball.physicsBody?.velocity.dx = dx
        
        createJumpEffect()
        hapticFeedback()
    }
    
    func createJumpEffect() {
        for i in 0..<8 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...6))
            particle.fillColor = ball.fillColor
            particle.position = ball.position
            particle.zPosition = 9
            
            let angle = (CGFloat(i) / 8.0) * .pi * 2
            let speed: CGFloat = 100
            
            addChild(particle)
            
            let moveAction = SKAction.moveBy(
                x: cos(angle) * speed,
                y: sin(angle) * speed,
                duration: 0.3
            )
            let fadeAction = SKAction.fadeOut(withDuration: 0.3)
            let group = SKAction.group([moveAction, fadeAction])
            let remove = SKAction.removeFromParent()
            
            particle.run(SKAction.sequence([group, remove]))
        }
        
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        ball.run(SKAction.sequence([scaleUp, scaleDown]))
    }
    
    func hapticFeedback() {
        #if !targetEnvironment(simulator)
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        #endif
    }
    
    // MARK: - Oyun Döngüsü
    override func update(_ currentTime: TimeInterval) {
        let targetY = ball.position.y + 100
        if targetY > cameraNode.position.y {
            cameraNode.position.y = targetY
            
            let newScore = Int(targetY / 50)
            if newScore > score {
                score = newScore
                scoreLabel.text = "\(score)"
                
                scoreLabel.run(SKAction.sequence([
                    SKAction.scale(to: 1.5, duration: 0.1),
                    SKAction.scale(to: 1.0, duration: 0.1)
                ]))
            }
        }
        
        if ball.position.y > lastPlatformY - size.height {
            generateNextPlatform()
        }
        
        cleanupPlatforms()
        
        if ball.position.x < -ballRadius {
            ball.position.x = size.width + ballRadius
        } else if ball.position.x > size.width + ballRadius {
            ball.position.x = -ballRadius
        }
        
        if ball.position.y < cameraNode.position.y - size.height/2 - 200 {
            saveScore()
            gameOverCallback?()
        }
        
        updateBackground()
    }
    
    func cleanupPlatforms() {
        for node in children {
            if let platform = node as? SKShapeNode,
               platform.physicsBody?.categoryBitMask == PhysicsCategory.platform {
                if platform.position.y < cameraNode.position.y - size.height {
                    platform.removeFromParent()
                }
            }
        }
    }
    
    func updateBackground() {
        for node in backgroundNode.children {
            if let star = node as? SKShapeNode {
                if star.position.y < cameraNode.position.y - size.height {
                    star.position.y += size.height * 2
                    star.position.x = CGFloat.random(in: 0...size.width)
                }
            }
        }
    }
    
    func saveScore() {
        UserDefaults.standard.set(score, forKey: "lastScore")
        let highScore = UserDefaults.standard.integer(forKey: "highScore")
        if score > highScore {
            UserDefaults.standard.set(score, forKey: "highScore")
        }
    }
    
    // MARK: - Çarpışma
    func didBegin(_ contact: SKPhysicsContact) {
        let bodies = [contact.bodyA, contact.bodyB]
        
        for body in bodies {
            if body.categoryBitMask == PhysicsCategory.platform {
                if ball.physicsBody?.velocity.dy ?? 0 < 0 {
                    let flash = SKAction.sequence([
                        SKAction.colorize(with: .white, colorBlendFactor: 0.5, duration: 0.05),
                        SKAction.colorize(withColorBlendFactor: 0, duration: 0.05)
                    ])
                    ball.run(flash)
                }
            }
        }
    }
}
