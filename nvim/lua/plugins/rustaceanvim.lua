return {
  "mrcjkb/rustaceanvim",
  version = "^9",
  lazy = false, -- This plugin handles its own lazy-loading
  dependencies = {
    "mason-org/mason.nvim",
  },
  config = function()
    local mason_root = vim.env.MASON or (vim.fn.stdpath("data") .. "/mason")
    local extension_path = mason_root .. "/packages/codelldb/extension/"
    local codelldb_path = extension_path .. "adapter/codelldb"
    local liblldb_path = extension_path .. "lldb/lib/liblldb.dylib"

    local cfg = require("rustaceanvim.config")

    vim.g.rustaceanvim = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            cargo = {
              allFeatures = true,
              loadOutDirsFromCheck = true,
              buildScripts = {
                enable = true,
              },
            },
            procMacro = {
              enable = true,
            },
            checkOnSave = true,
            check = {
              command = "clippy",
              extraArgs = { "--all-targets" },
            },
          },
        },
      },
      dap = {
        adapter = cfg.get_codelldb_adapter(codelldb_path, liblldb_path),
      },
    }
  end,
}
