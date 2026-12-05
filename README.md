# omStrip
Compact Omarchy bar navigator replacing the built-in workspace widget. Workspace numbers and tiled and floating application icons are grouped by workspace, in left-to-right spatial order (top-to-bottom for equal x positions). The active workspace is highlighted, the focused window underlined, and other workspaces dimmed.

Click a number to switch workspaces; click an icon to focus its window even on another workspace. Hold the middle mouse button and drag a tiled window onto an icon to reorder or onto another workspace number to move there (experimental; left-button drag belongs to the Omarchy bar). Floating windows can be moved between workspaces, but are not swapped within a workspace. Scroll over the strip to switch workspaces. Tab into the strip, use arrows to select, Enter/Space to activate, Shift+arrows to move, Escape to leave.

Install by copying manifest.json, BarWidget.qml, move.py and i18n into ~/.config/omarchy/plugins/klaus.omstrip. Validate with omarchy plugin validate, put the widget after omarchy.menu, and disable omarchy.workspaces. Restart the shell to load changed QML. The strip queries local Hyprland window geometry on Hyprland events, with a five-second fallback while visible; no network requests are made.

All apps on the active workspace use original icon colors: focused 100%, others 75%. Other workspaces are tinted with the live bar foreground at 50%; hover restores original colors and full opacity.

## Requirements and removal

Tested on Omarchy 4.6.0rc3-1 / Hyprland 0.57.2. Requires the Omarchy Quickshell shell, hyprctl and Python 3. No network access or additional service is required. The plugin reads local client metadata, including window titles, and the Omarchy workspace mapping. It does not store or transmit them.

Disable with `omarchy plugin disable klaus.omstrip` and restore the stock widget with `omarchy bar put omarchy.workspaces --after omarchy.menu`. Remove with `omarchy plugin remove klaus.omstrip`.

The fallback geometry polling can be disabled with `omarchy bar set klaus.omstrip pollGeometry false --json`. Floating-window position updates without compositor events may then be delayed until the next event.

## Development

Run `python3 -m unittest discover -s tests -v` and `omarchy plugin validate .`. See AUDIT.md for current verification limits.
