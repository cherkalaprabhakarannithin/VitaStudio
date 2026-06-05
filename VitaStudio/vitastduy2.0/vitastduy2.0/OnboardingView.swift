import SwiftUI

struct OnboardingView: View {
    let complete: () -> Void
    
    @State private var logoScale = 0.82
    @State private var ringPulse = false
    @State private var selectedPage = 0
    
    private let pages = [
        OnboardingPage(
            icon: "graduationcap.fill",
            title: "Built for student brains",
            message: "Start with one tiny body reset, then focus on one study block at a time."
        ),
        OnboardingPage(
            icon: "figure.mind.and.body",
            title: "Move before you focus",
            message: "Stretch, breathe, walk, or reset your desk so your body is ready to sit with the task."
        ),
        OnboardingPage(
            icon: "leaf.fill",
            title: "Progress stays visible",
            message: "Your plant grows second by second. If attention slips, reset gently and try the next block."
        )
    ]
    
    var body: some View {
        ZStack {
            ForestBackground()
            
            VStack(spacing: 24) {
                Spacer(minLength: 16)
                
                ZStack {
                    Circle()
                        .stroke(VitaColors.accent.opacity(0.7), lineWidth: 14)
                        .frame(width: 190, height: 190)
                        .scaleEffect(ringPulse ? 1.16 : 0.86)
                        .opacity(ringPulse ? 0.08 : 0.68)
                    
                    Circle()
                        .fill(Color.white.opacity(0.64))
                        .frame(width: 164, height: 164)
                        .shadow(color: VitaColors.primary.opacity(0.22), radius: 22, x: 0, y: 12)
                    
                    Image("OnboardingIcon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 132, height: 132)
                        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                        .scaleEffect(logoScale)
                }
                .onAppear {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.68).repeatForever(autoreverses: true)) {
                        logoScale = 1.04
                    }
                    withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                        ringPulse = true
                    }
                }
                
                VStack(spacing: 8) {
                    Text("VitaStudio")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    Text("A kinder focus garden for students with ADHD")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                
                TabView(selection: $selectedPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 190)
                
                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == selectedPage ? VitaColors.primary : VitaColors.accent)
                            .frame(width: index == selectedPage ? 26 : 8, height: 8)
                            .animation(.easeInOut(duration: 0.22), value: selectedPage)
                    }
                }
                
                Button {
                    if selectedPage < pages.count - 1 {
                        withAnimation(.easeInOut(duration: 0.24)) {
                            selectedPage += 1
                        }
                    } else {
                        complete()
                    }
                } label: {
                    Label(selectedPage == pages.count - 1 ? "Start Studying" : "Next", systemImage: selectedPage == pages.count - 1 ? "leaf.fill" : "arrow.right")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundColor(.white)
                        .background(LiquidGlass(color: VitaColors.primary))
                        .cornerRadius(16)
                }
                .padding(.horizontal, 22)
                
                Button("Skip") {
                    complete()
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.gray)
                .padding(.bottom, 12)
            }
        }
    }
}

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let message: String
}

private struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: page.icon)
                .font(.system(size: 28, weight: .black))
                .foregroundColor(VitaColors.primary)
                .frame(width: 58, height: 58)
                .background(LiquidGlass(color: VitaColors.accent.opacity(0.62)))
                .cornerRadius(16)
            
            Text(page.title)
                .font(.system(size: 21, weight: .black, design: .rounded))
                .foregroundColor(VitaColors.dark)
                .multilineTextAlignment(.center)
            
            Text(page.message)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 28)
        }
    }
}
