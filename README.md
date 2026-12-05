# omStrip
Compact Omarchy bar navigator replacing the built-in workspace widget. Workspace numbers and tiled and floating application icons are grouped by workspace, in left-to-right spatial order (top-to-bottom for equal x positions). The active workspace is highlighted, the focused window underlined, and other workspaces dimmed.

Click a number to switch workspaces; click an icon to focus its window even on another workspace. Drag tiled windows onto an icon to reorder or onto another workspace number to move there. Floating windows can be moved between workspaces, but are not swapped within a workspace. Scroll over the strip to switch workspaces. Tab into the strip, use arrows to select, Enter/Space to activate, Shift+arrows to move, Escape to leave.

Install by copying manifest.json, BarWidget.qml, move.py and i18n into ~/.config/omarchy/plugins/klaus.omstrip. Validate with omarchy plugin validate, put the widget after omarchy.menu, and disable omarchy.workspaces. Restart the shell to load changed QML. The strip queries local Hyprland window geometry every 700 ms while multiple windows exist; no network requests are made.

The focused app uses its original icon colors at 100%; other icons are tinted with the live bar foreground: other windows on the active workspace 75%, other workspaces 50%; hover restores full opacity.
