return {
  "nvim-tree/nvim-tree.lua",
  opts = {
    -- Re-root + refresh the tree when cwd changes (e.g. Enter in
    -- `FzfLua git_worktrees`, which runs `:cd` into the selected worktree).
    sync_root_with_cwd = true,
    view = {
      side = "left",
      width = function()
        return math.floor(vim.o.columns * 0.25)
      end,
      float = {
        enable = false,
      },
    },
    diagnostics = {
      enable = true,
      icons = {
        hint = "󰠠",
        info = "",
        warning = "",
        error = "",
      },
    },
    update_focused_file = {
      enable = true,
      update_root = {
        enable = false,
        ignore_list = {},
      },
    },
    trash = {
      cmd = "trash",
    },
    renderer = {
      highlight_git = "name",
      group_empty = false,
      root_folder_label = ":t",
      indent_width = 1,
      indent_markers = {
        enable = true,
        icons = {
          corner = "└ ",
          edge = "│ ",
          item = "│ ",
          none = "  ",
        },
      },
      icons = {
        show = {
          file = true,
          folder = true,
          folder_arrow = false,
          git = true,
        },
        glyphs = {
          default = "",
          symlink = "",
          git = {
            unstaged = "",
            staged = "",
            unmerged = "",
            renamed = "",
            deleted = "",
            untracked = "",
            ignored = "",
          },
          folder = {
            default = "",
            open = "",
            empty = "",
            empty_open = "",
            symlink = "",
          },
        },
      },
    },
  },
}
