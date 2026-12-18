import Provider
import SwiftUI

public struct SettingsView: View {
  @StateObject private var aboutViewModel: AboutViewModel = getProvider().get()
#if os(iOS)
  @EnvironmentObject private var iconSettings: AppIconSettings
#endif
  private let close: () -> Void

  public init(close: @escaping @autoclosure () -> Void) {
    self.close = close
  }

  public var body: some View {
    NavigationStack {
      Form {
#if os(iOS)
        if iconSettings.supportsAlternateIcons {
          AppIconSettingsSections(settings: iconSettings)
        }
#endif
        Section("About") {
          NavigationLink {
            AboutView(viewModel: aboutViewModel)
          } label: {
            HStack(spacing: 12) {
              Image(systemName: "info")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 29, height: 29)
                .background(.blue, in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
              Text("About Swiftly")
              Spacer()
              if case let .content(about) = aboutViewModel.state {
                Text(about.appVersion)
                  .foregroundStyle(.secondary)
              }
            }
          }
        }
      }
      .formStyle(.grouped)
      .navigationTitle("Settings")
#if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
#endif
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Close", action: close)
        }
      }
    }
  }
}
