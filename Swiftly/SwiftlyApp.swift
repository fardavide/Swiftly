import AboutPresentation
import CurrencyApi
import CurrencyData
import HomePresentation
import Nuke
import Provider
import SwiftUI
#if os(iOS)
import UIKit
#endif

@main
struct SwiftlyApp: App {

  private let provider = Provider.start()
#if os(iOS)
  @Environment(\.scenePhase) private var scenePhase
  @StateObject private var iconSettings = AppIconSettings()
#endif
  
  init() {
    SwiftlyModule().start(with: provider)
    ImagePipeline.shared = ImagePipeline(configuration: .withURLCache)
  }

  var body: some Scene {
    WindowGroup {
#if os(iOS)
      HomeView()
        .environmentObject(iconSettings)
        .onChange(of: scenePhase, initial: true) { _, phase in
          if phase == .active {
            Task { await iconSettings.refresh() }
          }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
          if scenePhase == .active {
            Task { await iconSettings.refresh() }
          }
        }
        .alert("Couldn’t change app icon", isPresented: Binding(
          get: { iconSettings.changeFailure != nil },
          set: { if !$0 { iconSettings.dismissFailure() } }
        )) {
          Button("OK", role: .cancel, action: iconSettings.dismissFailure)
        } message: {
          Text(iconSettings.changeFailure ?? "")
        }
#else
      HomeView()
#endif
    }
  }
}
