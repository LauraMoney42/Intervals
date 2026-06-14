import SwiftUI

@main
struct IntervalsApp: App {
    @State private var showingSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()

                if showingSplash {
                    KindCodeSplashView(isShowing: $showingSplash)
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .animation(.easeOut(duration: 0.3), value: showingSplash)
        }
    }
}
