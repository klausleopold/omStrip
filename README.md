# omStrip

![omStrip workspace strip](preview.png)
Compact Omarchy bar navigator replacing the built-in workspace widget. Workspace numbers and tiled and floating application icons are grouped by workspace, in left-to-right spatial order (top-to-bottom for equal x positions). The active workspace is highlighted, the focused window underlined, and other workspaces dimmed.

Click a number to switch workspaces; click an icon to focus its window even on another workspace. Window drag-and-drop is intentionally not supported; the native bar handles widget dragging. Scroll over the strip to switch workspaces. Tab into the strip, use arrows to select, Enter/Space to activate, Shift+arrows to move, Escape to leave.

## Installation

Upgrading from 1.0.0: remove the old `klaus.omstrip` plugin before installing the renamed plugin.

```sh
omarchy plugin add https://github.com/klausleopold/omStrip.git --enable
omarchy bar move klausleopold.omstrip --after omarchy.menu
omarchy plugin disable omarchy.workspaces
```

The stock workspace widget is disabled only by this explicit command. Restart the shell if updated QML is not loaded. The strip queries local Hyprland window geometry on Hyprland events, with a five-second fallback while visible; no network requests are made.

All apps on the active workspace use original icon colors: focused 100%, others 75%. Other workspaces are tinted with the live bar foreground at 50%; hover restores original colors and full opacity.

## Requirements and removal

Tested on Omarchy 4.6.0rc3-1 / Hyprland 0.57.2. Requires the Omarchy Quickshell shell, hyprctl and Python 3. No network access or additional service is required. The plugin reads local client metadata, including window titles, and the Omarchy workspace mapping. It does not store or transmit them.

Disable with `omarchy plugin disable klausleopold.omstrip` and restore the stock widget with `omarchy bar put omarchy.workspaces --after omarchy.menu`. Remove with `omarchy plugin remove klausleopold.omstrip`.

The fallback geometry polling can be disabled with `omarchy bar set klausleopold.omstrip pollGeometry false --json`. Floating-window position updates without compositor events may then be delayed until the next event.

## Development

Run `python3 -m unittest discover -s tests -v` and `omarchy plugin validate .`. See AUDIT.md for current verification limits.
