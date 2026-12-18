import AboutDomain
import Foundation

struct AppIconPreferencesStore {
  private let defaults: UserDefaults

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  func load(currentIcon: AppIcon) -> AppIconPreferences {
    var preferences = AppIconPreferences(currentIcon: currentIcon)
    if let savedIcon = defaults.string(forKey: "selectedAppIcon").flatMap(AppIcon.init(rawValue:)) {
      preferences.selectedIcon = savedIcon
    }
    if let savedSeasonalPreference = defaults.object(forKey: "seasonalAppIconsEnabled") as? Bool {
      preferences.seasonalIconsEnabled = savedSeasonalPreference
    }
    save(preferences)
    return preferences
  }

  func save(_ preferences: AppIconPreferences) {
    defaults.set(preferences.selectedIcon.rawValue, forKey: "selectedAppIcon")
    defaults.set(preferences.seasonalIconsEnabled, forKey: "seasonalAppIconsEnabled")
  }
}
