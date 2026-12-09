return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    signs = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "▁" },
      topdelete = { text = "‾" },
      changedelete = { text = "│" },
      untracked = { text = "┆" },
    },
    signs_staged = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "▁" },
      topdelete = { text = "‾" },
      changedelete = { text = "│" },
      untracked = { text = "┆" },
    },
    preview_config = {
      border = "rounded",
      style = "minimal",
      relative = "cursor",
      row = 0,
      col = 1,
    },
    on_attach = function(bufnr)
      local gs = require("gitsigns")
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
      end

      -- Hunk navigation
      map("n", "]h", function()
        if vim.wo.diff then
          vim.cmd.normal({ "]c", bang = true })
        else
          gs.nav_hunk("next")
        end
      end, "Next git hunk")
      map("n", "[h", function()
        if vim.wo.diff then
          vim.cmd.normal({ "[c", bang = true })
        else
          gs.nav_hunk("prev")
        end
      end, "Prev git hunk")

      -- Hunk actions
      map("n", "<leader>gp", gs.preview_hunk, "Git: preview hunk")
      map("n", "<leader>gS", gs.stage_hunk, "Git: stage hunk")
      map("v", "<leader>gS", function()
        gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Git: stage selection")
      map("n", "<leader>gr", gs.reset_hunk, "Git: reset hunk")
      map("v", "<leader>gr", function()
        gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Git: reset selection")
      map("n", "<leader>gR", gs.reset_buffer, "Git: reset buffer")
      map("n", "<leader>gu", gs.undo_stage_hunk, "Git: undo stage hunk")
      map("n", "<leader>gl", function()
        gs.blame_line({ full = true })
      end, "Git: blame line")
      map("n", "<leader>gt", gs.toggle_current_line_blame, "Git: toggle inline blame")

      -- Text object
      map({ "o", "x" }, "ih", gs.select_hunk, "Git: select hunk")
    end,
  },
}
