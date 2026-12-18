import AboutDomain
import Foundation
import Testing
@testable import AboutPresentation

@MainActor
struct AppIconSettingsTests {
  @Test
  func restoresSavedSelectionWhenChristmasEnds() async throws {
    let suiteName = "AppIconSettingsTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let system = FakeAppIconSystem()
    var date = try #require(ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z"))
    let timeZone = try #require(TimeZone(secondsFromGMT: 0))
    let settings = AppIconSettings(
      system: system,
      store: AppIconPreferencesStore(defaults: defaults),
      now: { date },
      timeZone: { timeZone }
    )

    await settings.refresh()
    #expect(system.displayedIcon == .christmas)
    date = try #require(ISO8601DateFormatter().date(from: "2027-01-08T00:00:00Z"))
    await settings.refresh()

    #expect(system.displayedIcon == .standard)
    #expect(settings.preferences.selectedIcon == .standard)
  }

  @Test
  func disablingSeasonalIconsRestoresSavedIconAndPersistsToggle() async throws {
    let suiteName = "AppIconSettingsTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let system = FakeAppIconSystem()
    let date = try #require(ISO8601DateFormatter().date(from: "2026-12-18T12:00:00Z"))
    let store = AppIconPreferencesStore(defaults: defaults)
    let settings = AppIconSettings(system: system, store: store, now: { date })

    await settings.refresh()
    await settings.setSeasonalIconsEnabled(false)

    #expect(system.displayedIcon == .standard)
    #expect(!store.load(currentIcon: .standard).seasonalIconsEnabled)
  }

  @Test
  func selectingStandardDuringChristmasPreservesSeasonalOverride() async throws {
    let suiteName = "AppIconSettingsTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let system = FakeAppIconSystem()
    system.displayedIcon = .christmas
    let date = try #require(ISO8601DateFormatter().date(from: "2026-12-18T12:00:00Z"))
    let store = AppIconPreferencesStore(defaults: defaults)
    let settings = AppIconSettings(system: system, store: store, now: { date })

    await settings.select(.standard)

    #expect(system.displayedIcon == .christmas)
    #expect(settings.preferences.seasonalIconsEnabled)
    #expect(store.load(currentIcon: .christmas).selectedIcon == .standard)
    #expect(system.changes.isEmpty)
  }

  @Test
  func christmasCanBeSelectedOutsideTheSeason() async throws {
    let suiteName = "AppIconSettingsTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let system = FakeAppIconSystem()
    let date = try #require(ISO8601DateFormatter().date(from: "2027-07-01T12:00:00Z"))
    let store = AppIconPreferencesStore(defaults: defaults)
    let settings = AppIconSettings(system: system, store: store, now: { date })

    await settings.select(.christmas)
    await settings.refresh()

    #expect(system.displayedIcon == .christmas)
    #expect(store.load(currentIcon: .christmas).selectedIcon == .christmas)
    #expect(system.changes == [.christmas])
  }

  @Test
  func reportsSystemFailureAndReadsBackTheDisplayedIcon() async throws {
    let suiteName = "AppIconSettingsTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let system = FakeAppIconSystem()
    system.onSet = { _ in throw FakeAppIconSystem.ChangeError.changeFailed }
    let date = try #require(ISO8601DateFormatter().date(from: "2026-12-18T12:00:00Z"))
    let settings = AppIconSettings(system: system, store: AppIconPreferencesStore(defaults: defaults), now: { date })

    await settings.refresh()

    #expect(settings.changeFailure != nil)
    #expect(settings.displayedIcon == .standard)
  }

  @Test
  func appliesLatestPreferenceWhenItChangesDuringAnIconChange() async throws {
    let suiteName = "AppIconSettingsTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let system = FakeAppIconSystem()
    let date = try #require(ISO8601DateFormatter().date(from: "2026-12-18T12:00:00Z"))
    let settings = AppIconSettings(system: system, store: AppIconPreferencesStore(defaults: defaults), now: { date })
    system.onSet = { [weak settings] icon in
      if icon == .christmas {
        await settings?.setSeasonalIconsEnabled(false)
      }
    }

    await settings.refresh()

    #expect(system.changes == [.christmas, .standard])
    #expect(settings.displayedIcon == .standard)
  }
}

@MainActor
private final class FakeAppIconSystem: AppIconSystem {
  enum ChangeError: Error {
    case changeFailed
  }

  var supportsAlternateIcons = true
  var displayedIcon: AppIcon = .standard
  var onSet: ((AppIcon) async throws -> Void)?
  private(set) var changes: [AppIcon] = []

  func setIcon(_ icon: AppIcon) async throws {
    changes.append(icon)
    try await onSet?(icon)
    displayedIcon = icon
  }
}
