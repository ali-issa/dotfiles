-- Dart/Flutter (incl. Flame) development.
--
-- IMPORTANT: dartls and `dart format` ship INSIDE the Flutter SDK, not via Mason.
-- flutter-tools starts dartls itself, so dartls is intentionally absent from
-- mason-lspconfig's ensure_installed in lspconfig.lua. Do NOT add it there — the
-- two would race over the same client and clobber each other.
--
-- The global `LspAttach` autocmd in lspconfig.lua fires for the dartls client
-- this plugin starts, so gd/gR/gi/K/<leader>la/<leader>rn etc. work in Dart
-- buffers with no extra wiring here.
return {
  "nvim-flutter/flutter-tools.nvim",
  ft = { "dart" },
  cmd = { "FlutterRun", "FlutterDevices", "FlutterEmulators", "FlutterDevTools" },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "hrsh7th/cmp-nvim-lsp",
    "stevearc/dressing.nvim", -- nicer vim.ui.select for FlutterDevices/FlutterEmulators
  },
  config = function()
    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    require("flutter-tools").setup({
      ui = { border = "rounded", notification_style = "native" },
      -- Plain SDK on $PATH is auto-detected. If you switch to fvm
      -- (recommended for per-project SDK pinning), set fvm = true.
      fvm = false,
      root_patterns = { ".git", "pubspec.yaml" },
      widget_guides = { enabled = true }, -- needs the `dart` treesitter parser
      closing_tags = { highlight = "Comment", prefix = "// ", enabled = true },
      dev_log = { enabled = true, open_cmd = "botright 15split" }, -- app/Flame logs
      -- nvim-dap-based debugging — flip to true once you wire up nvim-dap.
      debugger = { enabled = false, run_via_dap = false },
      lsp = {
        capabilities = capabilities,
        settings = {
          showTodos = true,
          completeFunctionCalls = true,
          renameFilesWithClasses = "prompt",
          enableSnippets = true,
          updateImportsOnRename = true,
          -- Line length is best set per-project in analysis_options.yaml
          -- (formatter.page_width); the Dart 3.7+ formatter reads that and
          -- ignores ad-hoc --line-length. Uncomment to force a global default:
          -- lineLength = 100,
        },
      },
    })
  end,
}
