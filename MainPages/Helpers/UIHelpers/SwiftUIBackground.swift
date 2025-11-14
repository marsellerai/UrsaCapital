import SwiftUI

/// A view that displays an animated set of circles with varying scales and positions.
fileprivate struct CircleAnimationView: View {
    
    /// State variables to control the animation of each circle.
    @State private var value1: CGFloat = -1
    @State private var value2: CGFloat = -1
    @State private var value3: CGFloat = 1
    
    var body: some View {
        GeometryReader { proxy in
            let min = min(proxy.size.width * 1.5, proxy.size.height * 2.0)
            ZStack {
                Color.clear
                
                // Circle 2 Animation
                let scale2 = 1 + value2 * 0.3
                CircleView(size: min, scale: scale2, radius: min * 0.2, color: Color.pink, value: $value2)
                    .offset(x: sin(min * scale2), y: cos(min * scale2))
                
                // Circle 1 Animation
                let scale1 = 1 + value1 * 0.3
                CircleView(size: min, scale: scale1, radius: min * 0.2, color: Color.orange, value: $value1)
                    .offset(x: cos(min * scale1), y: sin(min * scale1))
                
                // Circle 3 Animation
                let scale3 = 1 + value3 * 0.3
                CircleView(size: min, scale: scale3, radius: min * 0.2, color: Color.purple, value: $value3)
                    .offset(x: sin(min * scale3), y: cos(min * scale3))
            }
            .onAppear {
                // Start animations with different durations and repeating patterns
                DispatchQueue.main.async {
                    withAnimation(Animation.easeInOut(duration: 12.0).repeatForever(autoreverses: true)) {
                        value3 = -1
                    }
                    withAnimation(Animation.easeInOut(duration: 8.0).repeatForever(autoreverses: true)) {
                        value2 = 1
                    }
                    withAnimation(Animation.easeInOut(duration: 16.0).repeatForever(autoreverses: true)) {
                        value1 = 1
                    }
                }
            }
        }
    }
}

/// A view that represents a single animated circle with a specific size, scale, and color.
fileprivate struct CircleView: View {
    
    let size: CGFloat
    let scale: CGFloat
    let radius: CGFloat
    let color: Color
    @Binding var value: CGFloat
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .scaleEffect(scale)
            .modifier(CircleAnimation(radius: radius * scale, value: value))
    }
}

/// A custom animatable modifier that applies a circular motion to the view it is applied to.
fileprivate struct CircleAnimation: AnimatableModifier {
    
    let radius: CGFloat
    var value: CGFloat = 0
    
    /// The animatable data for the modifier, allowing the animation system to interpolate the value.
    var animatableData: CGFloat {
        get { value }
        set { value = newValue }
    }
    
    func body(content: Content) -> some View {
        content.offset(
            x: radius * cos(value * (2 * CGFloat.pi)),
            y: radius * sin(value * (2 * CGFloat.pi))
        )
    }
}

/// A view representing the theme for the authentication screen, with animated circles and ellipses.
struct AuthTheme: View {
    
    public init() {}
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                // Background color
                Color(hex: "1A1B2D")
                    .ignoresSafeArea()
                
                // Animated circles in the background
                CircleAnimationView()
                    .opacity(0.3)
                    .blendMode(.screen)
                CircleAnimationView()
                    .blendMode(.screen)
                    .blur(radius: 28)
                
                // Decorative ellipses
                Ellipse()
                    .fill(Color(red: 0.44, green: 0.69, blue: 0.96))
                    .frame(width: 162.26, height: 493.71)
                    .blur(radius: 56)
                    .rotationEffect(.degrees(-12))
                    .offset(x: -250, y: size.height - 645)
                
                Ellipse()
                    .fill(Color(red: 0.67, green: 0.95, blue: 0.96))
                    .frame(width: 162.26, height: 493.71)
                    .blur(radius: 95)
                    .rotationEffect(.degrees(6.39))
                    .offset(x: 250, y: size.height - 645)
                
                Ellipse()
                    .fill(Color(hex: "2e234d"))
                    .frame(width: 360.00, height: 250)
                    .blur(radius: 50)
                    .offset(x: 0, y: -250)
                
                // Randomly positioned small white circles (stars) for additional effect
                ForEach(0..<100) { _ in
                    Circle()
                        .fill(Color.white)
                        .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                        .opacity(Double.random(in: 0.5...1))
                        .position(x: CGFloat.random(in: 0...size.width),
                                  y: CGFloat.random(in: 0...size.height))
                }
                
                // Semi-transparent overlay to darken the background
                Rectangle()
                    .fill(Color(hex: "1A1B2D"))
                    .ignoresSafeArea()
                    .opacity(0.3)
            }
        }
    }
}

#Preview {
    AuthTheme()
}
