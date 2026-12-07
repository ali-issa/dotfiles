return {
  "nvim-tree/nvim-tree.lua",
  -- dependencies = "nvim-tree/nvim-web-devicons",

  opts = {
    -- Re-root + refresh the tree when cwd changes (e.g. Enter in
    -- `FzfLua git_worktrees`, which runs `:cd` into the selected worktree).
    sync_root_with_cwd = true,
    view = {
      side = "left",
      width = function()
        return math.floor(vim.o.columns * 0.3)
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
      update_cwd = false,
      ignore_list = {},
    },
    trash = {
      cmd = "trash",
    },
    renderer = {
      highlight_git = true,
      group_empty = false,
      root_folder_modifier = ":t",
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
          -- default = "",
          -- symlink = "",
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
  config = function(_, opts)
    local nvimtree = require("nvim-tree")
    nvimtree.setup(opts)
  end,
}
