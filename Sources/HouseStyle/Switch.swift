import SwiftUI

/// The house switch: the system switch in the house green. In `Snapshot`
/// renders it draws its own copy instead, because an app that isn't active
/// (a test runner never is) draws system switches grey whether on or off.
///
///     Toggle("Weekly stats", isOn: $on).toggleStyle(.houseSwitch)
///     Toggle("", isOn: $on).labelsHidden().toggleStyle(.houseSwitch(showsLabel: false))
public struct HouseSwitchToggleStyle: ToggleStyle {
    /// False where the label is hidden, so a snapshot doesn't stretch to fill the row
    var showsLabel = true
    @Environment(\.houseSnapshot) private var snapshot
    @Environment(\.controlSize) private var controlSize

    public func makeBody(configuration: Configuration) -> some View {
        if snapshot {
            let drawn = DrawnSwitch(isOn: configuration.isOn, size: controlSize)
                .onTapGesture { configuration.isOn.toggle() }
            if showsLabel {
                HStack(alignment: .center, spacing: 8) {
                    configuration.label
                    Spacer(minLength: 8)
                    drawn
                }
            } else {
                drawn
            }
        } else {
            Toggle(configuration)
                .toggleStyle(.switch)
                .tint(AppColors.toggle)
        }
    }
}

public extension ToggleStyle where Self == HouseSwitchToggleStyle {
    static var houseSwitch: HouseSwitchToggleStyle { HouseSwitchToggleStyle() }
    static func houseSwitch(showsLabel: Bool) -> HouseSwitchToggleStyle { HouseSwitchToggleStyle(showsLabel: showsLabel) }
}

/// A copy of the system switch, measured from macOS 26's: a capsule track
/// with a white capsule knob
private struct DrawnSwitch: View {
    let isOn: Bool
    let size: ControlSize

    private var track: CGSize {
        switch size {
        case .mini: return CGSize(width: 36, height: 17)
        case .small: return CGSize(width: 44, height: 21)
        default: return CGSize(width: 54, height: 25)
        }
    }

    var body: some View {
        let inset: CGFloat = 2
        let knob = CGSize(width: (track.width * 0.6).rounded(), height: track.height - inset * 2)
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(isOn ? AppColors.toggle : Color.primary.opacity(0.1))
            Capsule()
                .fill(Color.white)
                .frame(width: knob.width, height: knob.height)
                .shadow(color: .black.opacity(0.18), radius: 1.2, y: 0.5)
                .padding(inset)
        }
        .frame(width: track.width, height: track.height)
        .accessibilityHidden(true)
    }
}

private struct HouseSnapshotKey: EnvironmentKey {
    static let defaultValue = false
}

public extension EnvironmentValues {
    /// True while `Snapshot` renders a view
    var houseSnapshot: Bool {
        get { self[HouseSnapshotKey.self] }
        set { self[HouseSnapshotKey.self] = newValue }
    }
}
