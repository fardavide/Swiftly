struct HomeState {
  var isSettingsOpen: Bool
}

extension HomeState {
  static let initial = HomeState(
    isSettingsOpen: false
  )
}
