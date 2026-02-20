import SwiftUI
internal import Combine

struct MainMenuView: View {
    let startGame: () -> Void
    @State private var highScore = UserDefaults.standard.integer(forKey: "highScore")
    
    var body: some View {
        ZStack {
            // Hareketli arka plan
            AnimatedBackground()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Logo
                Text("NANO")
                    .font(.system(size: 60, weight: .black, design: .rounded))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 20)
                
                Text("JUMP")
                    .font(.system(size: 60, weight: .black, design: .rounded))
                    .foregroundColor(.purple)
                    .shadow(color: .purple, radius: 20)
                    .offset(y: -20)
                
                Spacer()
                
                // Yüksek skor
                VStack(spacing: 10) {
                    Text("EN YUKSEK SKOR")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(highScore)")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.white.opacity(0.1))
                )
                
                Spacer()
                
                // Oyna butonu
                Button(action: startGame) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("OYNA")
                            .font(.title2.bold())
                    }
                    .foregroundColor(.black)
                    .frame(width: 200, height: 60)
                    .background(
                        LinearGradient(colors: [.cyan, .purple],
                                     startPoint: .leading,
                                     endPoint: .trailing)
                    )
                    .cornerRadius(30)
                    .shadow(color: .cyan.opacity(0.5), radius: 15)
                }
                .pressEffect()
                
                // Nasıl oynanır
                VStack(spacing: 15) {
                    HStack(spacing: 20) {
                        Image(systemName: "hand.tap.fill")
                            .font(.title2)
                            .foregroundColor(.cyan)
                        
                        Text("Ekrana dokunarak zıpla")
                            .foregroundColor(.white)
                    }
                    
                    HStack(spacing: 20) {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.title2)
                            .foregroundColor(.purple)
                        
                        Text("Her zıplamada yön değişir")
                            .foregroundColor(.white)
                    }
                }
                .font(.subheadline)
                .padding()
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            highScore = UserDefaults.standard.integer(forKey: "highScore")
        }
    }
}

// Buton basma efekti
struct PressEffect: ViewModifier {
    @State private var isPressed = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressed = true }
                    .onEnded { _ in isPressed = false }
            )
    }
}

extension View {
    func pressEffect() -> some View {
        modifier(PressEffect())
    }
}

// Hareketli arka plan
struct AnimatedBackground: View {
    @State private var offset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Ana arka plan
                Color(red: 0.05, green: 0.05, blue: 0.1)
                    .ignoresSafeArea()
                
                // Hareketli çizgiler
                ForEach(0..<5) { i in
                    MovingLine(offset: offset + CGFloat(i) * 100,
                              speed: Double(i) * 0.5 + 1,
                              color: i % 2 == 0 ? Color.cyan : Color.purple)
                }
                
                // Parçacıklar
                ParticlesView()
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                offset = 1000
            }
        }
    }
}

struct MovingLine: View {
    let offset: CGFloat
    let speed: Double
    let color: Color
    
    var body: some View {
        Rectangle()
            .fill(color.opacity(0.1))
            .frame(width: 2, height: 200)
            .offset(y: -offset)
            .rotationEffect(.degrees(45))
    }
}

struct ParticlesView: View {
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    @State private var particles: [Particle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
            }
        }
        .onReceive(timer) { _ in
            updateParticles()
        }
    }
    
    func updateParticles() {
        // Yeni parçacık ekle
        if Bool.random() {
            let newParticle = Particle(
                id: UUID(),
                position: CGPoint(x: CGFloat.random(in: 0...400), y: 800),
                size: CGFloat.random(in: 2...6),
                color: Bool.random() ? .cyan : .purple,
                opacity: Double.random(in: 0.3...0.8),
                speed: CGFloat.random(in: 1...3)
            )
            particles.append(newParticle)
        }
        
        // Parçacıkları güncelle
        for index in particles.indices {
            particles[index].position.y -= particles[index].speed
            particles[index].opacity -= 0.01
        }
        
        // Ekran dışına çıkanları sil
        particles.removeAll { $0.position.y < 0 || $0.opacity <= 0 }
    }
}

struct Particle: Identifiable {
    let id: UUID
    var position: CGPoint
    var size: CGFloat
    var color: Color
    var opacity: Double
    var speed: CGFloat
}
