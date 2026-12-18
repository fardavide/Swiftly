import Testing
@testable import HomePresentation

@MainActor
struct HomeViewModelTests {
  @Test
  func opensSettings() {
    let viewModel = HomeViewModel()

    viewModel.send(.openSettings)

    #expect(viewModel.state.isSettingsOpen)
  }

  @Test
  func closesSettings() {
    let viewModel = HomeViewModel(initialState: HomeState(isSettingsOpen: true))

    viewModel.send(.closeSettings)

    #expect(!viewModel.state.isSettingsOpen)
  }
}
