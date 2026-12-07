# Kanata Keyboard Configuration

Cross-platform keyboard remapping config (replaces Karabiner-Elements on macOS and works on Linux).

## What's Mapped (`kanata.kbd`)

| Input | Output | Notes |
| :--- | :--- | :--- |
| `CapsLock` (tap < 150 ms) | `Escape` | Instant tap for Vim/Neovim |
| `CapsLock` (hold > 180 ms or chord) | `Left Control` | `tap-hold-press` activates `Ctrl` immediately on chords (e.g. `Caps+Space`) |
| `Left Cmd + h/j/k/l` | `Left / Down / Up / Right` | `Cmd+C/V/Tab` etc. keep working normally |
| `Ctrl + Left Cmd + j/k` | `Ctrl + Down / Up` | Handled automatically via `(unmod (lmet) ...)` |
| `Shift + Left Cmd + h/j/k/l` | `Shift + Arrows` | Text selection |

> Emergency exit while running Kanata interactively: `lctl + spc + esc` (physical keys before remapping).

---

## macOS Setup

### 1. Install Kanata

```zsh
brew install kanata
```

> **Note:** Do not use `sudo brew services start kanata` — Homebrew's bundled plist can have a CI runner home path baked in. Use the LaunchDaemon plists in `launchd/` below instead.

### 2. Install `Karabiner-DriverKit-VirtualHIDDevice` (exact version match)

Kanata on macOS uses Karabiner's standalone virtual HID driver (you do **not** need the full Karabiner-Elements app).

> **Version match matters:** Kanata `v1.12.0` requires **`Karabiner-DriverKit-VirtualHIDDevice v6.2.0`**. Newer major versions (e.g. v8.x) change the IPC protocol and will cause `connect_failed asio.system:2`. If you upgrade Kanata later, check `docs/setup-macos.md` in the Kanata repo for the matching driver version.

1. Download and install `Karabiner-DriverKit-VirtualHIDDevice-6.2.0.pkg` from:
   https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice/releases/tag/v6.2.0
2. Activate the DriverKit system extension:
   ```zsh
   sudo /Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager forceActivate
   ```
3. Approve the extension in **System Settings → General → Login Items & Extensions → Driver Extensions** (if prompted).
4. Verify it is active:
   ```zsh
   systemextensionsctl list | grep -i pqrs
   # should show: [activated enabled]
   ```

### 3. Grant macOS Permissions

Enable **`/opt/homebrew/opt/kanata/bin/kanata`** in both:

- **Input Monitoring:**
  ```zsh
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
  ```
- **Accessibility:**
  ```zsh
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
  ```

Use `+` → `Cmd + Shift + G` → `/opt/homebrew/opt/kanata/bin/kanata`.

> If testing interactively inside a terminal (Terminal / Rex Server / Alacritty), macOS attributes permission checks to the terminal app too. Once running via `launchd` below, only `kanata` itself needs the permissions.

### 4. Validate & Test Manually (Optional)

```zsh
# Validate syntax
kanata --check --cfg ~/.config/kanata/kanata.kbd

# Test manually (needs root for the virtual HID socket)
sudo '/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon' &
sudo /opt/homebrew/opt/kanata/bin/kanata --cfg ~/.config/kanata/kanata.kbd
```

When done testing, press `Ctrl+C` and stop the manual daemon:
```zsh
sudo pkill -f Karabiner-VirtualHIDDevice-Daemon
```

### 5. Auto-Start on Boot (LaunchDaemons)

Both plists live in `~/.config/kanata/launchd/` (update the username in `com.jtroo.kanata.plist` if installing on another machine):

```zsh
sudo cp ~/.config/kanata/launchd/*.plist /Library/LaunchDaemons/
sudo chown root:wheel /Library/LaunchDaemons/org.pqrs.Karabiner-VirtualHIDDevice-Daemon.plist /Library/LaunchDaemons/com.jtroo.kanata.plist
sudo chmod 644 /Library/LaunchDaemons/org.pqrs.Karabiner-VirtualHIDDevice-Daemon.plist /Library/LaunchDaemons/com.jtroo.kanata.plist

sudo launchctl bootstrap system /Library/LaunchDaemons/org.pqrs.Karabiner-VirtualHIDDevice-Daemon.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/com.jtroo.kanata.plist
```

---

## Day-to-Day Commands (macOS)

```zsh
# Validate after editing kanata.kbd
kanata --check --cfg ~/.config/kanata/kanata.kbd

# Restart Kanata to apply config changes
sudo launchctl kickstart -k system/com.jtroo.kanata

# Stop Kanata temporarily (keyboard immediately returns to normal)
sudo launchctl bootout system/com.jtroo.kanata

# Start Kanata again
sudo launchctl bootstrap system /Library/LaunchDaemons/com.jtroo.kanata.plist

# Stop / start both Kanata and the virtual HID daemon
sudo launchctl bootout system/com.jtroo.kanata
sudo launchctl bootout system/org.pqrs.Karabiner-VirtualHIDDevice-Daemon

sudo launchctl bootstrap system /Library/LaunchDaemons/org.pqrs.Karabiner-VirtualHIDDevice-Daemon.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/com.jtroo.kanata.plist

# Check if running
sudo launchctl print system/com.jtroo.kanata | grep -E 'state|pid'

# Check logs
tail -f /var/log/kanata.log /var/log/kanata.err.log
```

---

## Linux Quick Notes

1. Install `kanata` (via package manager or `cargo install kanata`).
2. Add your user to `input` and `uinput` groups and create a udev rule for `/dev/uinput` (`KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"`), then reboot.
3. Run `kanata --cfg ~/.config/kanata/kanata.kbd` (or enable a systemd user unit).
4. If you want `Alt` instead of `Super` (`lmet`) for the `nav` layer on Linux, wrap the modifier alias in `(platform (macos) ...)` / `(platform (linux) ...)` blocks.
