import SwiftUI

struct ForestStyleAppView: View {
    @AppStorage("hasCompletedForestOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var store = ForestAppStore()
    @StateObject private var focusViewModel: FocusSessionViewModel
    @StateObject private var gardenViewModel: GardenViewModel
    @StateObject private var statsViewModel: StatsViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab = 0
    
    init() {
        let store = ForestAppStore()
        _store = StateObject(wrappedValue: store)
        _focusViewModel = StateObject(wrappedValue: FocusSessionViewModel(store: store))
        _gardenViewModel = StateObject(wrappedValue: GardenViewModel(store: store))
        _statsViewModel = StateObject(wrappedValue: StatsViewModel(store: store))
    }
    
    var body: some View {
        ZStack {
            ForestBackground()
            
            VStack(spacing: 0) {
                ForestAppHeader(coins: store.stats.coins, streak: store.stats.streak)
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                
                TabView(selection: $selectedTab) {
                    HomeView(focusViewModel: focusViewModel, statsViewModel: statsViewModel, selectedTab: $selectedTab)
                        .tag(0)
                    
                    FocusView(viewModel: focusViewModel)
                        .tag(1)
                    
                    GardenView(viewModel: gardenViewModel)
                        .tag(2)
                    
                    StatsView(viewModel: statsViewModel)
                        .tag(3)
                    
                    SettingsView()
                        .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .safeAreaInset(edge: .bottom) {
            ForestTabBar(selectedTab: $selectedTab)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                focusViewModel.handleScenePhaseBackground()
            }
        }
        .sheet(isPresented: $focusViewModel.showResetPrompt) {
            KinestheticResetSheet(viewModel: focusViewModel)
        }
        .fullScreenCover(isPresented: Binding(
            get: { !hasCompletedOnboarding },
            set: { if !$0 { hasCompletedOnboarding = true } }
        )) {
            OnboardingView {
                hasCompletedOnboarding = true
            }
        }
    }
}

struct ForestBackground: View {
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.97, green: 0.96, blue: 0.95),
                Color(red: 0.99, green: 0.97, blue: 0.96),
                VitaColors.accent.opacity(0.45)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct ForestAppHeader: View {
    let coins: Int
    let streak: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("VitaStudio")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text("ADHD-friendly study focus")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            HStack(spacing: 10) {
                HeaderPill(icon: "leaf.circle.fill", value: "\(coins)")
                HeaderPill(icon: "flame.fill", value: "\(streak)")
            }
        }
        .padding(16)
        .background(LiquidGlass(color: Color.white.opacity(0.68)))
        .cornerRadius(18)
    }
}

struct HeaderPill: View {
    let icon: String
    let value: String
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(VitaColors.primary)
            
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(VitaColors.dark)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(LiquidGlass(color: VitaColors.accent.opacity(0.6)))
        .cornerRadius(10)
    }
}

struct ForestTabBar: View {
    @Binding var selectedTab: Int
    
    private let items: [(String, String)] = [
        ("Home", "house.fill"),
        ("Focus", "timer"),
        ("Garden", "tree.fill"),
        ("Stats", "chart.bar.fill"),
        ("Settings", "gearshape.fill")
    ]
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(items.indices, id: \.self) { index in
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: items[index].1)
                            .font(.system(size: 17, weight: .bold))
                        Text(items[index].0)
                            .font(.caption2.weight(.bold))
                    }
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .foregroundColor(selectedTab == index ? .white : VitaColors.dark.opacity(0.62))
                    .background(selectedTab == index ? LiquidGlass(color: VitaColors.primary) : LiquidGlass(color: Color.white.opacity(0.25)))
                    .cornerRadius(13)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(items[index].0)
                .accessibilityAddTraits(selectedTab == index ? .isSelected : [])
            }
        }
        .padding(8)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }
}
