import Design
import Resources
import SwiftUI

public struct AboutView: View {
  @ObservedObject private var viewModel: AboutViewModel
  
  public init(viewModel: AboutViewModel) {
    self.viewModel = viewModel
  }
  
  public var body: some View {
    let state = viewModel.state
    VStack {
      switch state {
      case .loading:
        ProgressView()
      case .error:
        Text("Cannot get app version")
      case let .content(aboutUiModel):
        ContentView(uiModel: aboutUiModel)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .padding()
    .navigationTitle("About")
#if os(iOS)
    .navigationBarTitleDisplayMode(.inline)
#endif
    .toolbar {
      #if os(iOS)
      let ghPlacement: ToolbarItemPlacement = .bottomBar
      #else
      let ghPlacement: ToolbarItemPlacement = .automatic
      #endif
      ToolbarItem(placement: ghPlacement) {
        Link(destination: URL(string: "https://github.com/fardavide/Swiftly")!) {
          HStack {
            Image(asset: .gitHub)
              .resizable()
              .scaledToFit()
              .frame(height: 25)
            Image(systemSymbol: .starFill)
              .symbolRenderingMode(.multicolor)
              .symbolEffect(.pulse)
          }
        }
      }
    }
  }
}

private struct ContentView: View {
  private let uiModel: AboutUiModel
  
  init(uiModel: AboutUiModel) {
    self.uiModel = uiModel
  }
  
  var body: some View {
    VStack {
      Image(asset: .launchIcon)
        .resizable()
        .padding()
        .background(.blue, in: .buttonBorder)
        .frame(width: 100, height: 100)
        .clipShape(.buttonBorder)
        .shadow(radius: 10)
        .padding(.bottom)
      Text(uiModel.appName)
        .font(.largeTitle)
        .bold()
      Text("Version \(uiModel.appVersion)")
    }
  }
}

#Preview("Success") {
  NavigationStack {
    AboutView(viewModel: AboutViewModel.samples.success)
  }
}

#Preview("Error") {
  NavigationStack {
    AboutView(viewModel: AboutViewModel.samples.versionError)
  }
}
