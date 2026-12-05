# omStrip
Compact Omarchy bar navigator replacing the built-in workspace widget. Workspace numbers and tiled application icons are grouped by workspace, in horizontal layout order. The active workspace is highlighted, the focused window underlined, and offscreen windows in the active workspace dimmed.

Click a number to switch workspaces; click an icon to focus its window even on another workspace. Drag onto an icon to reorder or onto another workspace number to move there. Scroll over the strip to switch workspaces. Tab into the strip, use arrows to select, Enter/Space to activate, Shift+arrows to move, Escape to leave.

Install by copying manifest.json, BarWidget.qml, move.py and i18n into ~/.config/omarchy/plugins/klaus.omstrip. Validate with omarchy plugin validate, put the widget after omarchy.menu, and disable omarchy.workspaces. Restart the shell to load changed QML. The strip queries local Hyprland window geometry every 700 ms while multiple tiled windows exist; no network requests are made.

App icons are tinted with the live bar foreground: focused 100%, visible 75%, offscreen 35%, other workspaces 25%; hover restores full opacity.
