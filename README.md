# dotfiles

Personal macOS/Unix configuration tracked directly in `~/.config` as a normal git repository using an opt-in allowlist in [`.gitignore`](.gitignore).

## Stack

| Tool | Path | Notes |
| --- | --- | --- |
| **Zsh** | `zsh/` | `ZDOTDIR=~/.config/zsh`, plugins via `antidote`, prompt via `starship.toml` |
| **Rex** | `rex/` | Terminal & multiplexer (`init.lua`, `prefs.plist`, `custom-themes.json`, `sync-prefs`) |
| **Kanata** | `kanata/` | Cross-platform keyboard remapping (replaces Karabiner-Elements; see [`kanata/README.md`](kanata/README.md)) |
| **mise** | `mise/` | Runtime versions (Java, Node, Ruby) + SOPS/age-encrypted secrets |
| **Neovim** | `nvim/` | Custom Lua config + LogicLore theme |
| **Git** | `git/ignore` | Global gitignore |

> **Legacy snapshot:** Commit `540d152` preserves the previous `fish` + `alacritty` + `tmux` + `karabiner` setup if you ever need to reference it.

## How This Repo Works

- `~/.config` is a standard git repository — run `git` or `lazygit` directly inside `~/.config` (no bare-repo aliases).
- [`.gitignore`](.gitignore) uses `/*` to ignore top-level entries by default, then explicitly opts in tracked configs (`!zsh/`, `!rex/`, etc.).
- Inside any opted-in directory, git works normally (new files show up automatically). To track a brand-new top-level tool in `~/.config/`, add `!<tool>/` to `.gitignore`.

## Fresh Mac Setup

1. **Symlink `.zshenv`** so Zsh loads from `~/.config/zsh`:
   ```bash
   ln -sf ~/.config/zsh/.zshenv ~/.zshenv
   ```
2. **Zsh completions:** Regenerate tool completions (`docker`, `deno`, `rustup`, `uv`, `bun`):
   ```bash
   zcomp-refresh
   ```
3. **mise & secrets:**
   - Restore `~/.config/mise/age.txt` from your password manager and lock permissions:
     ```bash
     chmod 600 ~/.config/mise/age.txt
     ```
   - Restore `~/.config/mise/secrets.env.json` (both `age.txt` and `secrets.env.json` are gitignored since this repo is public).
   - Install configured runtimes:
     ```bash
     mise install
     ```
4. **Rex (keybindings, theme & GUI settings):**
   ```bash
   ~/.config/rex/sync-prefs import   # restores Workspace.* prefs + LogicLore theme (restart Rex after)
   rex config reload                 # loads ~/.config/rex/init.lua
   ```
   After changing GUI settings or themes in Rex later, export them back to git:
   ```bash
   ~/.config/rex/sync-prefs export
   ```
5. **Kanata:** Follow [`kanata/README.md`](kanata/README.md) to install the VirtualHIDDevice driver and LaunchDaemons. After editing `kanata/kanata.kbd`:
   ```bash
   kanata --check --cfg ~/.config/kanata/kanata.kbd
   sudo launchctl kickstart -k system/com.jtroo.kanata
   ```

## macOS Tips

### Use CotEditor as Default for Code & Text Files

Useful so `Cmd+Click` on `file://` links in Rex / CLIs opens files in CotEditor instead of VS Code:

```bash
brew install duti

# Broad macOS text & source-code UTIs
for uti in \
  public.plain-text public.source-code public.script public.shell-script \
  public.json public.yaml public.xml net.daringfireball.markdown; do
  duti -s com.coteditor.CotEditor "$uti" all
done

# Specific extensions VS Code tends to claim explicitly
for ext in \
  lua toml kbd md txt json jsonc yaml yml xml plist ini conf env \
  sh zsh bash fish py rb rs go java kt swift c cpp h hpp cs php ex exs \
  js jsx ts tsx mjs cjs css scss vue svelte sql graphql dockerfile; do
  duti -s com.coteditor.CotEditor ".$ext" all
done

# macOS protects public.html from the `all` role (error -54); set `editor` role instead
duti -s com.coteditor.CotEditor .html editor
```

### Global macOS Cursor Blink Speed

Terminal Neovim only toggles blinking on/off via `DECSCUSR` (`guicursor` requires both `blinkon` and `blinkoff` > 0). To adjust the system blink rate (in milliseconds, restart apps to apply):

```bash
defaults write -g NSTextInsertionPointBlinkPeriodOn -float 350
defaults write -g NSTextInsertionPointBlinkPeriodOff -float 350
```

Revert to macOS defaults (~560 ms):

```bash
defaults delete -g NSTextInsertionPointBlinkPeriodOn
defaults delete -g NSTextInsertionPointBlinkPeriodOff
```
