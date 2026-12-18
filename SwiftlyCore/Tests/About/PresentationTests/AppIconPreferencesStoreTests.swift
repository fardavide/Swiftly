import AboutDomain
import Foundation
import Testing
@testable import AboutPresentation

struct AppIconPreferencesStoreTests {
  @Test
  func migratesSystemSelectionBeforeSeasonalOverride() throws {
    let suiteName = "AppIconPreferencesStoreTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let store = AppIconPreferencesStore(defaults: defaults)

    let migrated = store.load(currentIcon: .standard)
    let afterSystemOverride = store.load(currentIcon: .christmas)

    #expect(migrated.selectedIcon == .standard)
    #expect(afterSystemOverride.selectedIcon == .standard)
  }

  @Test
  func preservesAPreviouslySelectedAlternateIcon() throws {
    let suiteName = "AppIconPreferencesStoreTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let store = AppIconPreferencesStore(defaults: defaults)

    #expect(store.load(currentIcon: .christmas).selectedIcon == .christmas)
    #expect(store.load(currentIcon: .standard).selectedIcon == .christmas)
  }
}
