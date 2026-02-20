import SwiftUI
import SpriteKit

struct GameContainerView: View {
    let goToMenu: () -> Void
    let gameOver: () -> Void
    
    var body: some View {
        ZStack {
            SpriteView(scene: createGameScene())
                .ignoresSafeArea()
            
            // UI Katmanı
            VStack {
                HStack {
                    Button(action: goToMenu) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                    }
                    Spacer()
                }
                Spacer()
            }
        }
    }
    
    func createGameScene() -> SKScene {
        let scene = GameScene(size: UIScreen.main.bounds.size)
        scene.scaleMode = .aspectFill
        scene.gameOverCallback = {
            gameOver()
        }
        return scene
    }
}
