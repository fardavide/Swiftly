import AboutPresentation
import ConverterPresentation
import Provider
import SwiftUI

public struct HomeView: View {
  @StateObject var viewModel: HomeViewModel = getProvider().get()
  
  public init() {}
  
  public var body: some View {
    NavigationStack {
      ConverterView()
        .navigationTitle("Swiftly")
        .toolbar {
          ToolbarItem(placement: .primaryAction) {
            Button {
              viewModel.send(.openSettings)
            } label: {
              Image(systemSymbol: .gearshape)
            }
            .accessibilityLabel("Settings")
          }
        }
        .sheet(isPresented: $viewModel.state.isSettingsOpen) {
          SettingsView(close: viewModel.send(.closeSettings))
        }
    }
  }
}

#Preview {
  getProvider()
    .register { AboutViewModel.samples.success }
    .register { ConverterViewModel.samples.success }
    .register { HomeViewModel() }
#if os(iOS)
  return HomeView().environmentObject(AppIconSettings())
#else
  return HomeView()
#endif
}
