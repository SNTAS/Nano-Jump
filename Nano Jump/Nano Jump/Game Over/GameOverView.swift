import SwiftUI

struct GameOverView: View {
    let score: Int
    let highScore: Int
    let restart: () -> Void
    let goToMenu: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("OYUN BITTI")
                    .font(.system(size: 50, weight: .black, design: .rounded))
                    .foregroundColor(.red)
                    .shadow(color: .red, radius: 20)
                    .scaleEffect(scale)
                    .opacity(opacity)
                
                VStack(spacing: 20) {
                    ScoreRow(title: "SKORUN", value: score, color: .cyan)
                    ScoreRow(title: "EN YUKSEK", value: highScore, color: .purple)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.cyan.opacity(0.5), lineWidth: 2)
                        )
                )
                .padding(.horizontal)
                
                Spacer()
                
                VStack(spacing: 20) {
                    Button(action: restart) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("TEKRAR OYNA")
                                .font(.title3.bold())
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.cyan)
                        .cornerRadius(15)
                    }
                    
                    Button(action: goToMenu) {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("ANA MENU")
                                .font(.title3.bold())
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(15)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

struct ScoreRow: View {
    let title: String
    let value: Int
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.gray)
            
            Spacer()
            
            Text("\(value)")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
    }
}
