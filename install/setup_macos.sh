#!/usr/bin/env bash
#
# Applies macOS system settings (Finder, Dock, screenshots, keyboard, ...).
# Run by ./install/setup.sh, or on its own to apply new settings:
#   ./install/setup_macos.sh
#   ./install/setup_macos.sh --dry-run   # show what would change, change nothing
#
# Safe to re-run:
# - A setting is only written if it differs from its current value.
# - Dock / Finder are only restarted if one of their settings changed, so a
#   re-run with nothing new doesn't touch open windows.
# - A setting that fails prints a warning instead of stopping the script.
#
# Global settings (keyboard, file extensions) apply to each app as it is
# relaunched; some need a logout.

if [[ "$(uname)" != "Darwin" ]]; then
  printf "Not macOS, skipping system settings.\n"
  exit 0
fi

dry_run=false
[[ "$1" == "--dry-run" ]] && dry_run=true

finder_plist="$HOME/Library/Preferences/com.apple.finder.plist"
changed=0
failed=0
restart_apps=()

#######################################
# Marks an app (e.g. Dock, Finder) to be restarted once at the end.
# Arguments:
#   App name, or empty for none.
#######################################
mark_restart() {
  [[ -z "$1" ]] && return
  [[ " ${restart_apps[*]} " == *" $1 "* ]] || restart_apps+=("$1")
}

#######################################
# Writes a `defaults` value if it differs from the current one.
# Arguments:
#   [-currentHost]  Optional. Write the per-host preference.
#   Domain (e.g. com.apple.dock, NSGlobalDomain).
#   Key.
#   Type: bool, int, float or string.
#   Value.
#   App to restart if the value changed (optional).
#######################################
set_default() {
  local host=()
  if [[ "$1" == "-currentHost" ]]; then
    host=(-currentHost)
    shift
  fi
  local domain=$1 key=$2 type=$3 value=$4 app=$5
  local expected current
  # `defaults read` prints booleans as 1 / 0
  case "$type" in
    bool) [[ "$value" == true ]] && expected=1 || expected=0 ;;
    *) expected=$value ;;
  esac
  current=$(defaults "${host[@]}" read "$domain" "$key" 2>/dev/null)
  [[ "$current" == "$expected" ]] && return
  if $dry_run; then
    printf "  would set %s %s = %s (now: %s)\n" "$domain" "$key" "$value" "${current:-unset}"
    changed=$((changed + 1))
    return
  fi

  if defaults "${host[@]}" write "$domain" "$key" "-$type" "$value"; then
    printf "  set %s %s = %s\n" "$domain" "$key" "$value"
    changed=$((changed + 1))
    mark_restart "$app"
  else
    printf "  WARNING: could not set %s %s\n" "$domain" "$key" >&2
    failed=$((failed + 1))
  fi
}

#######################################
# Sets a nested value in Finder's preferences if it differs from the current
# one. Skips (with a note) keys Finder hasn't created yet.
# Arguments:
#   Key path (e.g. :DesktopViewSettings:IconViewSettings:iconSize).
#   PlistBuddy type: bool, real or string. (Finder stores numbers as reals.)
#   Value.
#######################################
set_finder_plist() {
  local path=$1 type=$2 value=$3
  local current
  current=$(/usr/libexec/PlistBuddy -c "Print $path" "$finder_plist" 2>/dev/null)
  if [[ "$type" == real ]]; then
    # Compare as numbers: PlistBuddy prints 100 as 100.000000
    [[ -n "$current" ]] && awk -v a="$current" -v b="$value" 'BEGIN { exit !(a + 0 == b + 0) }' && return
  else
    [[ "$current" == "$value" ]] && return
  fi
  if $dry_run; then
    printf "  would set Finder %s = %s (now: %s)\n" "$path" "$value" "${current:-unset}"
    changed=$((changed + 1))
    return
  fi

  if /usr/libexec/PlistBuddy -c "Set $path $value" "$finder_plist" 2>/dev/null ||
    /usr/libexec/PlistBuddy -c "Add $path $type $value" "$finder_plist" 2>/dev/null; then
    printf "  set Finder %s = %s\n" "$path" "$value"
    changed=$((changed + 1))
    mark_restart Finder
  else
    printf "  skipped Finder %s (not created yet; open Finder once and re-run)\n" "$path"
  fi
}

#######################################
# Unhides a folder in Finder if it is hidden.
# Arguments:
#   Folder path.
#   "sudo" if root is needed (optional).
#######################################
unhide_folder() {
  local dir=$1 use_sudo=$2
  [[ "$(stat -f '%Sf' "$dir")" == *hidden* ]] || return
  if $dry_run; then
    printf "  would unhide %s\n" "$dir"
    changed=$((changed + 1))
    return
  fi
  if ${use_sudo:+sudo} chflags nohidden "$dir"; then
    printf "  unhid %s\n" "$dir"
    changed=$((changed + 1))
    mark_restart Finder
  else
    printf "  WARNING: could not unhide %s\n" "$dir" >&2
    failed=$((failed + 1))
  fi
}

hotkeys_plist="$HOME/Library/Preferences/com.apple.symbolichotkeys.plist"
reload_hotkeys=false

#######################################
# Disables a keyboard shortcut from System Settings > Keyboard > Keyboard
# Shortcuts, keeping its key assignment so it can be turned back on there.
# Arguments:
#   Shortcut ID (key in AppleSymbolicHotKeys, e.g. 118 = Switch to Desktop 1).
#   Description, for output.
#   Default character code, key code and modifiers, used if the shortcut has
#   never been changed on this Mac (no entry yet).
#######################################
disable_hotkey() {
  local id=$1 name=$2 char=$3 keycode=$4 mods=$5
  local entry=":AppleSymbolicHotKeys:$id"
  local enabled p
  enabled=$(/usr/libexec/PlistBuddy -c "Print $entry:enabled" "$hotkeys_plist" 2>/dev/null)
  [[ "$enabled" == false ]] && return
  if $dry_run; then
    printf "  would disable shortcut: %s\n" "$name"
    changed=$((changed + 1))
    return
  fi
  # Keep the current key assignment, if there is one
  p=$(/usr/libexec/PlistBuddy -c "Print $entry:value:parameters:0" "$hotkeys_plist" 2>/dev/null) && char=$p
  p=$(/usr/libexec/PlistBuddy -c "Print $entry:value:parameters:1" "$hotkeys_plist" 2>/dev/null) && keycode=$p
  p=$(/usr/libexec/PlistBuddy -c "Print $entry:value:parameters:2" "$hotkeys_plist" 2>/dev/null) && mods=$p
  if defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$id" \
    "<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>$char</integer><integer>$keycode</integer><integer>$mods</integer></array><key>type</key><string>standard</string></dict></dict>"; then
    printf "  disabled shortcut: %s\n" "$name"
    changed=$((changed + 1))
    reload_hotkeys=true
  else
    printf "  WARNING: could not disable shortcut: %s\n" "$name" >&2
    failed=$((failed + 1))
  fi
}

# Quit System Settings if it's open, so it doesn't overwrite these settings.
if ! $dry_run && pgrep -xq "System Settings"; then
  osascript -e 'quit app "System Settings"'
fi

printf "Applying macOS settings\n"

# ----- General -------------------------------------------------------------
# Medium sidebar icons
set_default NSGlobalDomain NSTableViewDefaultSizeMode int 2
# Save new documents to disk, not iCloud
set_default NSGlobalDomain NSDocumentSaveNewDocumentsToCloud bool false
# Don't open Photos when a phone or camera is plugged in
set_default -currentHost com.apple.ImageCapture disableHotPlug bool true

# ----- Keyboard ------------------------------------------------------------
# Holding a key repeats it (e.g. hjkl in nvim) instead of showing the accent popup
set_default NSGlobalDomain ApplePressAndHoldEnabled bool false

# ----- Screenshots ---------------------------------------------------------
set_default com.apple.screencapture location string "$HOME/Desktop"
set_default com.apple.screencapture type string png

# ----- Finder --------------------------------------------------------------
# Allow quitting Finder with ⌘ + Q (also hides desktop icons)
set_default com.apple.finder QuitMenuItem bool true Finder
# New Finder windows open the home folder
set_default com.apple.finder NewWindowTarget string PfLo Finder
set_default com.apple.finder NewWindowTargetPath string "file://$HOME/" Finder
# Show drives, servers and removable media on the desktop
set_default com.apple.finder ShowExternalHardDrivesOnDesktop bool true Finder
set_default com.apple.finder ShowHardDrivesOnDesktop bool true Finder
set_default com.apple.finder ShowMountedServersOnDesktop bool true Finder
set_default com.apple.finder ShowRemovableMediaOnDesktop bool true Finder
# Show all filename extensions
set_default NSGlobalDomain AppleShowAllExtensions bool true Finder
# Show status bar, path bar and full path in the window title
set_default com.apple.finder ShowStatusBar bool true Finder
set_default com.apple.finder ShowPathbar bool true Finder
set_default com.apple.finder _FXShowPosixPathInTitle bool true Finder
# Keep folders on top when sorting by name
set_default com.apple.finder _FXSortFoldersFirst bool true Finder
# Search the current folder by default
set_default com.apple.finder FXDefaultSearchScope string SCcf Finder
# No warning when changing a file extension or emptying the Trash
set_default com.apple.finder FXEnableExtensionChangeWarning bool false Finder
set_default com.apple.finder WarnOnEmptyTrash bool false Finder
# Use column view in all Finder windows by default
# (other views: Nlsv = list, icnv = icon, glyv = gallery)
set_default com.apple.finder FXPreferredViewStyle string clmv Finder
# Spring-loaded folders, with no delay
set_default NSGlobalDomain com.apple.springing.enabled bool true Finder
set_default NSGlobalDomain com.apple.springing.delay float 0 Finder
# Don't create .DS_Store files on network or USB volumes
set_default com.apple.desktopservices DSDontWriteNetworkStores bool true
set_default com.apple.desktopservices DSDontWriteUSBStores bool true
# Icon views: snap to grid, grid spacing and icon size
for view in DesktopViewSettings FK_StandardViewSettings StandardViewSettings; do
  set_finder_plist ":$view:IconViewSettings:arrangeBy" string grid
  set_finder_plist ":$view:IconViewSettings:gridSpacing" real 100
  set_finder_plist ":$view:IconViewSettings:iconSize" real 60
done
# Expand the General, Open with and Sharing & Permissions panes in Get Info
for pane in General OpenWith Privileges; do
  set_finder_plist ":FXInfoPanesExpanded:$pane" bool true
done
# Show ~/Library and /Volumes
unhide_folder "$HOME/Library"
unhide_folder /Volumes sudo

# ----- Dock and Mission Control ---------------------------------------------
set_default com.apple.dock orientation string left Dock
set_default com.apple.dock autohide bool true Dock
set_default com.apple.dock tilesize int 36 Dock
set_default com.apple.dock mineffect string scale Dock
set_default com.apple.dock minimize-to-application bool true Dock
set_default com.apple.dock show-process-indicators bool true Dock
set_default com.apple.dock show-recents bool false Dock
# Make icons of hidden apps translucent
set_default com.apple.dock showhidden bool true Dock
# Highlight hover effect in stack grid view
set_default com.apple.dock mouse-over-hilite-stack bool true Dock
# Don't animate opening apps
set_default com.apple.dock launchanim bool false Dock
# Faster Mission Control animation; don't group windows by app
set_default com.apple.dock expose-animation-duration float 0.1 Dock
set_default com.apple.dock expose-group-by-app bool false Dock
# Turn off "Switch to Desktop 1-9": OmniWM uses Option + 1-9 to switch its own
# workspaces. Shortcut IDs 118-126; defaults are Control + 1-9.
desktop_keycodes=(18 19 20 21 23 22 26 28 25) # Key codes for 1-9
for n in {1..9}; do
  disable_hotkey $((117 + n)) "Switch to Desktop $n" $((48 + n)) "${desktop_keycodes[n - 1]}" 262144
done

# ----- Activity Monitor ----------------------------------------------------
set_default com.apple.ActivityMonitor OpenMainWindow bool true
set_default com.apple.ActivityMonitor ShowCategory int 0
set_default com.apple.ActivityMonitor SortColumn string CPUUsage
set_default com.apple.ActivityMonitor SortDirection int 0

# ----- Apply ---------------------------------------------------------------
if $dry_run; then
  printf "Dry run: %d settings would change. Nothing was changed.\n" "$changed"
  exit 0
fi
for app in "${restart_apps[@]}"; do
  printf "Restarting %s to apply its settings\n" "$app"
  killall "$app" &>/dev/null
done
if $reload_hotkeys; then
  # Apply keyboard shortcut changes without logging out
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
fi

if ((changed == 0 && failed == 0)); then
  printf "macOS settings already up to date.\n"
else
  printf "macOS settings: %d changed, %d failed.\n" "$changed" "$failed"
fi
