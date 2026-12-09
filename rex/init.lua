-- ~/.config/rex/init.lua
-- Replicates ~/.config/tmux/tmux.conf keybindings natively in Rex.
-- Reload after edits with: rex config reload
-- Validate with:           rex config check

local HOME = os.getenv("HOME") or ""
local REPOS_DIR = HOME .. "/repos"
local NOTES_DIR = HOME .. "/notes"
local TERMINAL_BLOCK = "com.superlogical.terminal"
local SHELL_FLAVOR = "com.superlogical.terminal.shell"

-- Helper: get the focused terminal's working directory.
-- Tries OSC 7 `pwd` first, then falls back to the OS process `cwd` (works even
-- when the shell/program hasn't emitted OSC 7).
local function current_cwd(ctx)
  local args = ctx and ctx.block_id and { block_id = ctx.block_id } or {}
  local res = rex.block.call(TERMINAL_BLOCK, "pwd", args)
  local pwd = res and res.pwd
  if pwd and pwd ~= "" then
    if pwd:sub(1, 7) == "file://" then
      pwd = pwd:gsub("^file://[^/]*", "")
      pwd = pwd:gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16))
      end)
    end
    return pwd
  end
  local proc = rex.block.call(TERMINAL_BLOCK, "process", args)
  if proc then
    if proc.foreground and proc.foreground.cwd and proc.foreground.cwd ~= "" then
      return proc.foreground.cwd
    end
    if proc.child and proc.child.cwd and proc.child.cwd ~= "" then
      return proc.child.cwd
    end
  end
  return HOME
end

-- Helper: find the 1-based index of the current window in session.view()
local function find_current_window_index(ctx, view)
  local windows = view and view.windows or {}
  local cur_win_id = nil
  if ctx and ctx.block_id then
    local desc = rex.session.describe_block{ block_id = ctx.block_id }
    cur_win_id = desc and desc.window_id
  end
  cur_win_id = cur_win_id or (view and view.active_window_id)
  for i, w in ipairs(windows) do
    if w.window_id == cur_win_id then
      return i
    end
  end
  return #windows
end

-- Helper: switch the Mac client to a newly created window.
-- Without a brief pause, queued client actions can execute before Rex.app has
-- applied the window_created/window_moved event to its tab bar (landing 1 tab off).
local function focus_new_window(window_id, tab_index)
  rex.session.focus_window{ window_id = window_id }
  rex.exec({ "/bin/sleep", "0.05" })
  rex.client.queue("client.tab.goto", { index = tab_index })
end

-- Helper: open a new tab running a command in cwd and switch the client to it.
local function open_tool_tab(ctx, label, argv, cwd)
  local win = rex.session.new_window{
    window_label = label,
    focus = true,
    layout = rex.layout.block{
      flavor = SHELL_FLAVOR,
      options = {
        cwd = cwd or current_cwd(ctx),
        command = argv,
      },
    },
  }
  if win and win.window_id then
    focus_new_window(win.window_id, -1)
  end
end

-- =============================================================================
-- DIRECT (NO-PREFIX) BINDINGS
-- =============================================================================

rex.bind("alt+h", "client.tab.previous") -- tmux: M-h previous-window
rex.bind("alt+l", "client.tab.next")     -- tmux: M-l next-window
rex.bind("alt+;", "pane.zoom")           -- tmux: M-; resize-pane -Z

-- Migrated from Rex Settings → Shortcuts
rex.bind("shift+cmd+l", "pane.split", { direction = "right" })
rex.bind("shift+cmd+k", "pane.split", { direction = "up" })
rex.bind("shift+cmd+j", "pane.split", { direction = "down" })
rex.bind("shift+cmd+m", "client.toolbar.reveal")

-- Unbind replaced default shortcuts
rex.unbind("shift+cmd+right")
rex.unbind("shift+cmd+up")
rex.unbind("shift+cmd+down")
rex.unbind("alt+cmd+left")
rex.unbind("alt+cmd+right")
rex.unbind("alt+cmd+up")
rex.unbind("alt+cmd+down")
rex.unbind("alt+cmd+t")

-- Vim-aware Ctrl+h/j/k/l pane navigation (mirrors vim-tmux-navigator).
-- Passes the key through when nvim/vim/fzf is focused; otherwise moves Rex focus.
local function is_vim_pane(ctx)
  local proc = rex.block.call(TERMINAL_BLOCK, "process", { block_id = ctx and ctx.block_id })
  if not proc then
    return false
  end
  local function matches(p)
    local name = p and (p.name or p.argv0)
    if not name then
      return false
    end
    name = name:lower():gsub("^%-", "")
    return name == "nvim" or name == "vim" or name == "vi" or name == "view" or name == "fzf"
  end
  if matches(proc.foreground) then
    return true
  end
  if proc.ancestors then
    for _, p in ipairs(proc.ancestors) do
      if matches(p) then
        return true
      end
    end
  end
  return false
end

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if is_vim_pane(ctx) then
      return false
    end
    rex.session.focus_direction{ direction = dir, wrap = false }
    return true
  end)
end

-- Accidental-Esc guard for AI CLIs (claude / agy):
-- Keeps single-tap CapsLock=Esc instant in nvim/zsh/etc., but inside claude/agy
-- swallows the first Esc tap so a CapsLock misclick won't abort execution.
-- Sliding ~1s window: 1 tap = ignored, 2 taps = 1x Esc (stop), 3 taps = 2x Esc (rewind).
local function is_ai_cli_pane(ctx)
  local proc = rex.block.call(TERMINAL_BLOCK, "process", { block_id = ctx and ctx.block_id })
  if not proc then
    return false
  end
  local function matches(p)
    if not p then
      return false
    end
    for _, field in ipairs({ p.name, p.argv0, p.invoked_path, p.path, p.script }) do
      if type(field) == "string" then
        local low = field:lower()
        if low:find("claude", 1, true) or low == "agy" or low:find("/agy", 1, true) then
          return true
        end
      end
    end
    return false
  end
  if matches(proc.foreground) then
    return true
  end
  if proc.ancestors then
    for _, p in ipairs(proc.ancestors) do
      if matches(p) then
        return true
      end
    end
  end
  return false
end

local last_ai_esc = {}
rex.bind("escape", function(ctx)
  if not is_ai_cli_pane(ctx) then
    return false -- pass straight through to nvim, zsh, lazygit, etc.
  end
  local key = (ctx and ctx.block_id) or "default"
  local now = os.time()
  local prev = last_ai_esc[key]
  last_ai_esc[key] = now
  if prev and (now - prev) <= 1 then
    return false -- gate is open: pass Escape through (2nd tap = stop, 3rd = rewind)
  end
  return true -- swallow first accidental tap
end)

-- =============================================================================
-- PREFIX (Ctrl+Space) — WINDOW & PANE MANAGEMENT
-- =============================================================================

-- Helper: bind a Ctrl+Space prefix sequence AND its Ctrl-rollover twin
-- (so holding Ctrl slightly into the second key when typing fast still fires).
local function bind_prefix(key, action, args)
  rex.bind("ctrl+space>" .. key, action, args)
  if not key:find("ctrl+", 1, true) then
    rex.bind("ctrl+space>ctrl+" .. key, action, args)
  end
end

-- Send Ctrl+Space through to the terminal on double-tap
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })

-- Splits (Rex inherits cwd automatically)
bind_prefix("shift+'", "pane.split", { direction = "down" })  -- tmux: "
bind_prefix("v",       "pane.split", { direction = "right" }) -- tmux: v
bind_prefix("shift+5", "pane.split", { direction = "right" }) -- tmux: %

-- Tabs / panes
rex.action{
  name = "new_tab_home",
  title = "New Tab in Home",
  category = "Tmux",
  run = function()
    local win = rex.session.new_window{
      focus = true,
      layout = rex.layout.block{
        flavor = SHELL_FLAVOR,
        options = { cwd = HOME },
      },
    }
    if win and win.window_id then
      focus_new_window(win.window_id, -1)
    end
  end,
}

rex.action{
  name = "new_tab_after",
  title = "New Tab After Current (Same Dir)",
  category = "Tmux",
  run = function(ctx)
    local view = rex.session.view{}
    local windows = view and view.windows or {}
    local idx = find_current_window_index(ctx, view)
    local next_win = windows[idx + 1]

    local win = rex.session.new_window{
      focus = true,
      layout = rex.layout.block{
        flavor = SHELL_FLAVOR,
        options = { cwd = current_cwd(ctx) },
      },
    }
    if not (win and win.window_id) then
      return
    end
    if next_win and next_win.window_id then
      rex.session.move_window{
        window_id = win.window_id,
        before_window_id = next_win.window_id,
      }
      focus_new_window(win.window_id, idx + 1)
    else
      focus_new_window(win.window_id, -1)
    end
  end,
}

bind_prefix("c",       "new_tab_home")          -- tmux: c new-window (at end, in $HOME)
bind_prefix("t",       "new_tab_after")         -- tmux: t new-window -a (after active, same dir)
bind_prefix("shift+1", "pane.move_to_new_tab")  -- tmux: ! break-pane
bind_prefix("shift+2", "pane.move_to_tab")      -- tmux: @ join-pane
bind_prefix("z",       "pane.zoom")             -- tmux: z zoom
bind_prefix("x",       "pane.close")            -- tmux: x kill-pane
bind_prefix("[",       "pane.copy_mode.enter")  -- tmux: [ copy-mode (vi keys built-in)
bind_prefix(",",       "client.tab.rename")     -- tmux: , rename-window
bind_prefix("shift+4", "session.rename")        -- tmux: $ rename-session
bind_prefix("m",       "pane.minimize_floating") -- equivalent to Cmd+Alt+M

local TOOLBAR_STATE_FILE = "/tmp/rex-toolbar-mode"
rex.action{
  name = "toggle_toolbar",
  title = "Toggle Toolbar (Show / Hide)",
  category = "UI",
  run = function()
    local cur = nil
    local f = io.open(TOOLBAR_STATE_FILE, "r")
    if f then
      cur = f:read("*l")
      f:close()
    end
    local next_mode = (cur == "hidden") and "always_show" or "hidden"
    local w = io.open(TOOLBAR_STATE_FILE, "w")
    if w then
      w:write(next_mode)
      w:close()
    end
    rex.client.queue("client.setting.interface.toolbar.auto_hide_toolbar", { value = next_mode })
  end,
}

bind_prefix("h", "toggle_toolbar")

-- Jump to tab 1..9
for i = 1, 9 do
  bind_prefix(tostring(i), "client.tab.goto", { index = i })
end

-- =============================================================================
-- REPEATABLE PANE RESIZING (tmux: bind -r H/J/K/L)
-- =============================================================================

rex.mode("resize", { exclusive = true })

for _, dir in ipairs({
  { key = "h", arrow = "left",  direction = "left" },
  { key = "j", arrow = "down",  direction = "down" },
  { key = "k", arrow = "up",    direction = "up" },
  { key = "l", arrow = "right", direction = "right" },
}) do
  rex.bind("resize/" .. dir.key,           "pane.resize", { direction = dir.direction, amount = 4 })
  rex.bind("resize/shift+" .. dir.key,     "pane.resize", { direction = dir.direction, amount = 4 })
  rex.bind("resize/" .. dir.arrow,         "pane.resize", { direction = dir.direction, amount = 4 })
end
rex.bind("resize/=",     "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q",     "client.mode.exit")

rex.action{
  name = "tmux_resize",
  title = "Resize Pane (Repeatable)",
  category = "Tmux",
  args = { direction = "string" },
  run = function(ctx, args)
    rex.client.queue("pane.resize", { direction = args.direction, amount = 4 })
    rex.client.queue("client.mode.enter", { name = "resize" })
  end,
}

bind_prefix("shift+h", "tmux_resize", { direction = "left" })
bind_prefix("shift+j", "tmux_resize", { direction = "down" })
bind_prefix("shift+k", "tmux_resize", { direction = "up" })
bind_prefix("shift+l", "tmux_resize", { direction = "right" })

-- =============================================================================
-- CYCLE PANES WHILE ZOOMED (tmux: bind -r a select-pane -t .+1 ; resize-pane -Z)
-- =============================================================================

rex.action{
  name = "cycle_zoomed_pane",
  title = "Cycle Next Pane (Keep Zoomed)",
  category = "Tmux",
  run = function()
    rex.session.focus_next_pane{ wrap = true }
    rex.session.zoom_block{ zoom = true }
  end,
}

bind_prefix("a", "cycle_zoomed_pane")

-- =============================================================================
-- POPUP FLOATING SHELL (tmux: bind j display-popup -w80% -h80%)
-- =============================================================================

rex.action{
  name = "popup_shell",
  title = "Floating Popup Shell",
  category = "Tmux",
  run = function(ctx)
    rex.session.new_layer{
      bounds = { 0.1, 0.1, 0.8, 0.8 },
      focus = true,
      layout = rex.layout.block{
        flavor = SHELL_FLAVOR,
        options = { cwd = current_cwd(ctx) },
      },
    }
  end,
}

bind_prefix("j", "popup_shell")

-- =============================================================================
-- APPLICATION SHORTCUTS (tmux: R serpl, g lazygit, A claude, N note, b notebook)
-- =============================================================================

rex.action{
  name = "open_serpl",
  title = "Open Serpl",
  category = "Tools",
  run = function(ctx)
    open_tool_tab(ctx, "serpl", { "/bin/zsh", "-lic", "exec serpl" })
  end,
}

rex.action{
  name = "open_lazygit",
  title = "Open Lazygit",
  category = "Tools",
  run = function(ctx)
    open_tool_tab(ctx, "lazygit", { "/bin/zsh", "-lic", "exec lazygit" })
  end,
}

rex.action{
  name = "split_claude",
  title = "Split Pane with Claude",
  category = "Tools",
  run = function(ctx)
    rex.session.new_split{
      direction = "horizontal",
      side = "after",
      layout = rex.layout.block{
        flavor = SHELL_FLAVOR,
        options = {
          cwd = current_cwd(ctx),
          command = { "/bin/zsh", "-lic", "exec claude" },
        },
      },
    }
  end,
}

rex.action{
  name = "new_note",
  title = "New Timestamped Note",
  category = "Tools",
  run = function(ctx)
    rex.exec({ "mkdir", "-p", NOTES_DIR })
    local filename = NOTES_DIR .. "/" .. os.date("%Y-%m-%d_%H%M%S") .. ".md"
    local header = os.date("# %A, %B %d, %Y at %H:%M:%S")
    open_tool_tab(ctx, "note", {
      "/bin/zsh", "-lc",
      'exec nvim "$1" -c "call setline(1, [\'$2\', \'\', \'\'])" -c "normal! G" +startinsert',
      "_", filename, header,
    }, NOTES_DIR)
  end,
}

rex.action{
  name = "open_notebook",
  title = "Open Notebook",
  category = "Tools",
  run = function(ctx)
    rex.exec({ "mkdir", "-p", NOTES_DIR })
    open_tool_tab(ctx, "notes", { "/bin/zsh", "-lic", "exec nvim ." }, NOTES_DIR)
  end,
}

bind_prefix("shift+r", "open_serpl")
bind_prefix("g",       "open_lazygit")
bind_prefix("shift+a", "split_claude")
bind_prefix("shift+n", "new_note")
bind_prefix("b",       "open_notebook")

-- =============================================================================
-- SESSION / WINDOW / REPO SWITCHERS (tmux: S, C-e, f, r)
-- =============================================================================

bind_prefix("k",       "session.switch")   -- switch session (was tmux: s choose-session)
bind_prefix("shift+s", "session.new")      -- tmux: S new session
bind_prefix("n",       "session.next")     -- next session
bind_prefix("p",       "session.previous") -- previous session
bind_prefix("ctrl+e",  "session.switch")   -- tmux: C-e fuzzy session switcher
bind_prefix("f",       "pane.go_to")       -- tmux: f fuzzy window/pane switcher

rex.action{
  name = "open_repo",
  title = "Open Repo in Neovim…",
  category = "Tools",
  run = function(ctx)
    local res = rex.exec({
      "/bin/sh", "-c",
      'ls -1t "$1" | while IFS= read -r d; do [ -d "$1/$d" ] && printf "%s\\n" "$d"; done',
      "_", REPOS_DIR,
    })
    if not res or not res.ok then
      return
    end
    local items = {}
    for line in res.stdout:gmatch("[^\r\n]+") do
      table.insert(items, line)
    end
    if #items == 0 then
      return
    end
    local picked = rex.ui.pick{
      title = "Open Repo in Neovim",
      placeholder = "Search ~/repos…",
      items = items,
    }
    if picked then
      open_tool_tab(ctx, picked, { "/bin/zsh", "-lic", "exec nvim ." }, REPOS_DIR .. "/" .. picked)
    end
  end,
}

bind_prefix("r", "open_repo")
