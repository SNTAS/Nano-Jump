import SwiftUI
import SpriteKit

struct ContentView: View {
    @State private var currentScene: String = "menu"
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            switch currentScene {
            case "menu":
                MainMenuView(startGame: { currentScene = "game" })
            case "game":
                GameContainerView(goToMenu: { currentScene = "menu" },
                                gameOver: { currentScene = "gameover" })
            case "gameover":
                GameOverView(score: UserDefaults.standard.integer(forKey: "lastScore"),
                           highScore: UserDefaults.standard.integer(forKey: "highScore"),
                           restart: { currentScene = "game" },
                           goToMenu: { currentScene = "menu" })
            default:
                MainMenuView(startGame: { currentScene = "game" })
            }
        }
    }
}

#Preview {
    ContentView()
}
