return {
  "mrcjkb/rustaceanvim",
  version = "^6", -- Recommended
  lazy = false, -- This plugin is already lazy
  dependencies = {
    "williamboman/mason.nvim",
  },
  config = function()
    -- Use $MASON environment variable for the installation path
    local extension_path = vim.env.MASON .. "/packages/codelldb/extension/"
    local codelldb_path = extension_path .. "adapter/codelldb"
    local liblldb_path = extension_path .. "lldb/lib/liblldb.dylib"
    -- If you are on Linux, replace the line above with:
    -- local liblldb_path = extension_path .. "lldb/lib/liblldb.so"

    local cfg = require("rustaceanvim.config")

    vim.g.rustaceanvim = {
      server = {
        settings = {
          ["rust-analyzer"] = {
            cargo = {
              allFeatures = true,
              loadOutDirsFromCheck = true,
              buildScripts = {
                enable = true,
              },
            },
            procMacro = {
              enable = true, -- Important for macro completion
            },
            checkOnSave = {
              command = "clippy",
              extraArgs = { "--all-targets" }, -- Include tests
            },
          },
        },
        cmd = function()
          local mason_registry = require("mason-registry")
          if mason_registry.is_installed("rust-analyzer") then
            -- This may need to be tweaked depending on the operating system.
            local ra = mason_registry.get_package("rust-analyzer")
            local ra_filename = ra:get_receipt()
              :get().links.bin["rust-analyzer"]
            return {
              ("%s/%s"):format(
                ra:get_installed_version(),
                ra_filename or "rust-analyzer"
              ),
            }
          else
            -- global installation
            return { "rust-analyzer" }
          end
        end,
      },
      dap = {
        adapter = cfg.get_codelldb_adapter(codelldb_path, liblldb_path),
      },
    }
  end,
}
