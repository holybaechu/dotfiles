import Quickshell
import Quickshell.Wayland

// niri has no theme-aware background, so draw it here where Theme
// already follows the light/dark setting.
PanelWindow {
    required property ShellScreen modelData

    screen: modelData
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell-background"
    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: Theme.color.bgDim
    // Click-through: a click on the bar's own surfaces doesn't close its popover.
    mask: Region {}
}
