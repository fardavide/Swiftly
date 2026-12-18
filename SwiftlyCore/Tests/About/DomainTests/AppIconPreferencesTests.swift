import Foundation
import Testing
@testable import AboutDomain

struct AppIconPreferencesTests {
  @Test(arguments: [
    ("2026-11-30T23:59:59Z", false),
    ("2026-12-01T00:00:00Z", true),
    ("2026-12-31T23:59:59Z", true),
    ("2027-01-01T00:00:00Z", true),
    ("2027-01-07T23:59:59Z", true),
    ("2027-01-08T00:00:00Z", false)
  ])
  func christmasSchedule(dateString: String, isChristmas: Bool) throws {
    let preferences = AppIconPreferences(currentIcon: .standard)
    let date = try #require(ISO8601DateFormatter().date(from: dateString))
    let timeZone = try #require(TimeZone(secondsFromGMT: 0))

    #expect(preferences.displayedIcon(on: date, in: timeZone) == (isChristmas ? .christmas : .standard))
  }

  @Test
  func christmasStartsAccordingToTheDeviceTimeZone() throws {
    let preferences = AppIconPreferences(currentIcon: .standard)
    let date = try #require(ISO8601DateFormatter().date(from: "2026-11-30T23:30:00Z"))
    let london = try #require(TimeZone(identifier: "Europe/London"))
    let rome = try #require(TimeZone(identifier: "Europe/Rome"))

    #expect(preferences.displayedIcon(on: date, in: london) == .standard)
    #expect(preferences.displayedIcon(on: date, in: rome) == .christmas)
  }
}
