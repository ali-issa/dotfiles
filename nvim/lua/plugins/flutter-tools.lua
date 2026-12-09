-- Dart/Flutter (incl. Flame) development.
--
-- IMPORTANT: dartls and `dart format` ship INSIDE the Flutter SDK, not via Mason.
-- flutter-tools starts dartls itself, so dartls is intentionally absent from
-- mason-lspconfig's ensure_installed in lspconfig.lua.
return {
  "nvim-flutter/flutter-tools.nvim",
  ft = { "dart" },
  cmd = { "FlutterRun", "FlutterDevices", "FlutterEmulators", "FlutterDevTools" },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "saghen/blink.cmp",
  },
  config = function()
    local capabilities = require("blink.cmp").get_lsp_capabilities()

    require("flutter-tools").setup({
      ui = { border = "rounded", notification_style = "native" },
      fvm = false,
      root_patterns = { ".git", "pubspec.yaml" },
      widget_guides = { enabled = true },
      closing_tags = { highlight = "Comment", prefix = "// ", enabled = true },
      dev_log = { enabled = true, open_cmd = "botright 15split" },
      debugger = { enabled = false, run_via_dap = false },
      lsp = {
        capabilities = capabilities,
        settings = {
          showTodos = true,
          completeFunctionCalls = true,
          renameFilesWithClasses = "prompt",
          enableSnippets = true,
          updateImportsOnRename = true,
        },
      },
    })
  end,
}
