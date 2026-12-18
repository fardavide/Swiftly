import Foundation

public enum AppIcon: String, CaseIterable, Sendable {
  case standard = "AppIcon"
  case christmas = "AppIconChristmas"

  public init(alternateName: String?) {
    self = alternateName.flatMap(Self.init(rawValue:)) ?? .standard
  }

  public var alternateName: String? {
    switch self {
    case .standard: nil
    case .christmas: rawValue
    }
  }
}

public struct AppIconPreferences: Equatable, Sendable {
  public var selectedIcon: AppIcon
  public var seasonalIconsEnabled: Bool

  public init(currentIcon: AppIcon) {
    selectedIcon = currentIcon
    seasonalIconsEnabled = true
  }

  public func displayedIcon(on date: Date, in timeZone: TimeZone) -> AppIcon {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    let components = calendar.dateComponents([.month, .day], from: date)
    if seasonalIconsEnabled, let month = components.month, let day = components.day,
       month == 12 || (month == 1 && day <= 7) {
      return .christmas
    }
    return selectedIcon
  }
}
