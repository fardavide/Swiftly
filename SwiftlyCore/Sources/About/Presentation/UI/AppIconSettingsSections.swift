#if os(iOS)
import AboutDomain
import Resources
import SwiftUI

struct AppIconSettingsSections: View {
  @ObservedObject var settings: AppIconSettings

  var body: some View {
    Group {
      Section {
        Toggle("Seasonal Icons", isOn: Binding(
          get: { settings.preferences.seasonalIconsEnabled },
          set: { enabled in
            Task { await settings.setSeasonalIconsEnabled(enabled) }
          }
        ))
      } header: {
        Text("Appearance")
      } footer: {
        Text("Automatically use the Christmas icon from December 1 through January 7.")
      }

      Section {
        ForEach(AppIcon.allCases, id: \.self) { icon in
          Button {
            Task { await settings.select(icon) }
          } label: {
            iconRow(icon)
          }
          .accessibilityAddTraits(settings.preferences.selectedIcon == icon ? .isSelected : [])
        }
      } header: {
        Text("App Icon")
      } footer: {
        if settings.preferences.selectedIcon != settings.displayedIcon,
           settings.preferences.seasonalIconsEnabled,
           !settings.isApplying, settings.changeFailure == nil {
          Text("Your selected icon will be restored when the seasonal icon is no longer active.")
        }
      }

      if settings.isApplying {
        Section {
          HStack {
            ProgressView()
            Text("Updating app icon…")
          }
        }
      }

      if let failure = settings.changeFailure {
        Section {
          Text("Couldn’t change app icon.")
            .font(.headline)
          Text(failure)
            .foregroundStyle(.secondary)
          Button("Dismiss", action: settings.dismissFailure)
        }
      }
    }
  }

  private func iconRow(_ icon: AppIcon) -> some View {
    HStack(spacing: 12) {
      Image(asset: icon.previewAsset)
        .resizable()
        .scaledToFit()
        .frame(width: 44, height: 44)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 4) {
        Text(icon.title)
          .foregroundStyle(.primary)
        if settings.displayedIcon == icon, settings.preferences.selectedIcon != icon {
          Text("Currently displayed")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }
      Spacer()
      if settings.preferences.selectedIcon == icon {
        Image(systemName: "checkmark")
          .fontWeight(.semibold)
          .accessibilityHidden(true)
      }
    }
    .contentShape(Rectangle())
  }
}

private extension AppIcon {
  var title: LocalizedStringKey {
    switch self {
    case .standard: "Default"
    case .christmas: "Christmas"
    }
  }

  var previewAsset: Asset {
    switch self {
    case .standard: .launchIcon
    case .christmas: .appIconChristmasPreview
    }
  }
}
#endif
