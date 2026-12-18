import AboutDomain
import Combine
import Foundation
#if os(iOS)
import UIKit
#endif

@MainActor
protocol AppIconSystem {
  var supportsAlternateIcons: Bool { get }
  var displayedIcon: AppIcon { get }
  func setIcon(_ icon: AppIcon) async throws
}

@MainActor
public final class AppIconSettings: ObservableObject {
  @Published public private(set) var preferences: AppIconPreferences
  @Published public private(set) var displayedIcon: AppIcon
  @Published public private(set) var changeFailure: String?
  @Published public private(set) var isApplying = false

  private let system: any AppIconSystem
  private let store: AppIconPreferencesStore
  private let now: () -> Date
  private let timeZone: () -> TimeZone

  public var supportsAlternateIcons: Bool { system.supportsAlternateIcons }

  init(
    system: any AppIconSystem,
    store: AppIconPreferencesStore,
    now: @escaping () -> Date = Date.init,
    timeZone: @escaping () -> TimeZone = { .autoupdatingCurrent }
  ) {
    self.system = system
    self.store = store
    self.now = now
    self.timeZone = timeZone
    displayedIcon = system.displayedIcon
    preferences = store.load(currentIcon: system.displayedIcon)
  }

  public func setSeasonalIconsEnabled(_ enabled: Bool) async {
    preferences.seasonalIconsEnabled = enabled
    store.save(preferences)
    await refresh()
  }

  public func select(_ icon: AppIcon) async {
    preferences.selectedIcon = icon
    store.save(preferences)
    await refresh()
  }

  public func dismissFailure() {
    changeFailure = nil
  }

  public func refresh() async {
    guard supportsAlternateIcons, !isApplying else { return }
    isApplying = true
    defer { isApplying = false }

    var requestedIcon: AppIcon
    repeat {
      requestedIcon = desiredIcon
      displayedIcon = system.displayedIcon
      guard displayedIcon != requestedIcon else {
        changeFailure = nil
        return
      }

      do {
        try await system.setIcon(requestedIcon)
        changeFailure = nil
      } catch {
        changeFailure = error.localizedDescription
      }
      displayedIcon = system.displayedIcon
    } while requestedIcon != desiredIcon
  }

  private var desiredIcon: AppIcon {
    preferences.displayedIcon(on: now(), in: timeZone())
  }
}

#if os(iOS)
public extension AppIconSettings {
  convenience init() {
    self.init(system: UIKitAppIconSystem(), store: AppIconPreferencesStore())
  }
}

@MainActor
private struct UIKitAppIconSystem: AppIconSystem {
  var supportsAlternateIcons: Bool { UIApplication.shared.supportsAlternateIcons }
  var displayedIcon: AppIcon { AppIcon(alternateName: UIApplication.shared.alternateIconName) }

  func setIcon(_ icon: AppIcon) async throws {
    try await UIApplication.shared.setAlternateIconName(icon.alternateName)
  }
}
#endif
