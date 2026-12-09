return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    "saghen/blink.cmp",
    {
      "folke/lazydev.nvim",
      ft = "lua",
      opts = {
        library = {
          { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        },
      },
    },
    "ibhagwan/fzf-lua",
    "towolf/vim-helm",
  },

  config = function()
    local ensure_installed = {
      "lua_ls",
      "eslint",
      "oxlint",
      "bashls",
      "clangd",
      "cssls",
      "dockerls",
      "emmet_ls",
      "gopls",
      "html",
      "jsonls",
      "marksman",
      "pyright",
      "sqls",
      "svelte",
      "tailwindcss",
      "yamlls",
      "ts_ls",
      "intelephense",
      "helm_ls",
      "prismals",
      "solidity_ls_nomicfoundation",
      "kotlin_lsp",
      "elixirls",
      "jdtls",
      "lemminx",
    }

    -- Fast-path empty publishDiagnostics for unopened/clean files (avoids O(N^2)
    -- vim.fn.bufexists() scans when servers like jdtls/spring-boot flush the workspace).
    local known_diag_uris = {}
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_get_name(bufnr) ~= "" then
        known_diag_uris[vim.uri_from_bufnr(bufnr)] = true
      end
    end
    vim.api.nvim_create_autocmd({ "BufAdd", "BufReadPost", "BufNewFile" }, {
      group = vim.api.nvim_create_augroup("UserLspDiagFastPath", { clear = true }),
      callback = function(ev)
        if vim.api.nvim_buf_get_name(ev.buf) ~= "" then
          known_diag_uris[vim.uri_from_bufnr(ev.buf)] = true
        end
      end,
    })
    local default_publish_diagnostics = vim.lsp.diagnostic.on_publish_diagnostics
    vim.lsp.handlers["textDocument/publishDiagnostics"] = function(err, params, ctx, config)
      if params and params.uri then
        if params.diagnostics and #params.diagnostics > 0 then
          known_diag_uris[params.uri] = true
        elseif not known_diag_uris[params.uri] then
          return
        end
      end
      return default_publish_diagnostics(err, params, ctx, config)
    end

    -- Apply blink.cmp capabilities to all LSP servers by default
    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    })

    -- Diagnostics UI
    vim.diagnostic.config({
      virtual_text = true,
      float = { source = "if_many", border = "rounded" },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = " ",
          [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.HINT] = "󰠠 ",
          [vim.diagnostic.severity.INFO] = " ",
        },
      },
    })

    -- Buffer-local LSP keymaps on attach
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
      callback = function(ev)
        local keymap = vim.keymap
        local opts = { buffer = ev.buf, silent = true }

        local function map(mode, lhs, rhs, desc)
          keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
        end

        map("n", "gR", "<cmd>FzfLua lsp_references<CR>", "Show LSP references")
        map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
        map("n", "gd", "<cmd>FzfLua lsp_definitions<CR>", "Show LSP definitions")
        map("n", "gi", "<cmd>FzfLua lsp_implementations<CR>", "Show LSP implementations")
        map("n", "gt", "<cmd>FzfLua lsp_type_definitions<CR>", "Show LSP type definitions")
        map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "See code actions")
        map("n", "<leader>rn", vim.lsp.buf.rename, "Smart rename")
        map("n", "<leader>D", "<cmd>FzfLua diagnostics_document<CR>", "Buffer diagnostics")
        map("n", "gl", vim.diagnostic.open_float, "Line diagnostics")
        map("n", "[d", function()
          vim.diagnostic.jump({ count = -1 })
        end, "Prev diagnostic")
        map("n", "]d", function()
          vim.diagnostic.jump({ count = 1 })
        end, "Next diagnostic")
        map("n", "K", vim.lsp.buf.hover, "Hover docs")
        map("n", "<leader>rs", "<cmd>LspRestart<CR>", "Restart LSP")
      end,
    })

    -- Server-specific configurations (native Neovim 0.11/0.12 vim.lsp.config)
    vim.lsp.config("svelte", {
      on_attach = function(client, _)
        vim.api.nvim_create_autocmd("BufWritePost", {
          pattern = { "*.js", "*.ts" },
          callback = function(ctx)
            client:notify("$/onDidChangeTsOrJsFile", { uri = ctx.match })
          end,
        })
      end,
    })

    vim.lsp.config("emmet_ls", {
      filetypes = {
        "html",
        "typescriptreact",
        "javascriptreact",
        "css",
        "sass",
        "scss",
        "less",
        "svelte",
      },
    })

    vim.lsp.config("solidity_ls_nomicfoundation", {
      filetypes = { "solidity" },
    })

    vim.lsp.config("cssls", {
      settings = {
        css = {
          validate = true,
          lint = {
            unknownAtRules = "ignore",
          },
        },
      },
    })

    vim.lsp.config("tailwindcss", {
      filetypes = { "css", "html", "typescriptreact", "javascriptreact" },
      settings = {
        tailwindCSS = {
          classAttributes = {
            "class",
            "className",
            "classList",
            "ngClass",
            ".*ClassName.*",
            "base",
            "variants",
          },
          experimental = {
            classRegex = {
              "tv\\(([^)]*)\\)",
              "\\[(['\"])[^'\"]*\\1\\]",
            },
          },
        },
      },
    })

    vim.lsp.config("ts_ls", {
      settings = {
        typescript = {
          watchOptions = {
            excludeDirectories = { "docker/tmp" },
          },
        },
      },
    })

    -- Only one of oxlint/eslint attaches: oxlint when an oxlint config exists, else eslint.
    local oxlint_markers = { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts" }

    vim.lsp.config("oxlint", {
      root_dir = function(bufnr, on_dir)
        local fname = vim.api.nvim_buf_get_name(bufnr)
        local f = vim.fs.find(oxlint_markers, { upward = true, path = fname })[1]
        if f then
          on_dir(vim.fs.dirname(f))
        end
      end,
    })

    vim.lsp.config("eslint", {
      root_dir = function(bufnr, on_dir)
        local fname = vim.api.nvim_buf_get_name(bufnr)
        if vim.fs.find(oxlint_markers, { upward = true, path = fname })[1] then
          return
        end
        local f = vim.fs.find({
          "eslint.config.js",
          "eslint.config.mjs",
          "eslint.config.cjs",
          "eslint.config.ts",
          "eslint.config.mts",
          "eslint.config.cts",
          ".eslintrc",
          ".eslintrc.js",
          ".eslintrc.cjs",
          ".eslintrc.json",
          ".eslintrc.yaml",
          ".eslintrc.yml",
        }, { upward = true, path = fname })[1]
        if f then
          on_dir(vim.fs.dirname(f))
        end
      end,
    })

    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
          completion = { callSnippet = "Replace" },
        },
      },
    })

    vim.lsp.config("sqls", {
      filetypes = { "sql" },
      settings = {
        sqls = {
          connections = {
            {
              driver = "postgresql",
              dataSourceName = "host=127.0.0.1 port=5432 user=postgres dbname=rapide-go sslmode=disable",
            },
          },
        },
      },
    })

    vim.lsp.config("helm_ls", {
      settings = {
        ["helm-ls"] = {
          yamlls = {
            enabled = true,
            diagnosticsLimit = 0,
            path = "yaml-language-server",
          },
        },
      },
    })

    vim.lsp.config("clangd", {
      filetypes = { "c", "cpp", "objc", "objcpp" },
    })

    vim.lsp.config("kotlin_lsp", {
      filetypes = { "kotlin" },
      root_markers = {
        "settings.gradle",
        "settings.gradle.kts",
        "build.gradle",
        "build.gradle.kts",
        "pom.xml",
        "workspace.json",
        ".git",
      },
    })

    vim.lsp.config("lemminx", {
      filetypes = { "xml", "xsd", "xsl", "xslt", "svg" },
      settings = {
        xml = {
          format = {
            splitAttributes = "preserve",
            maxLineWidth = 280,
          },
        },
      },
    })

    vim.lsp.config("elixirls", {
      filetypes = { "elixir", "eelixir", "heex", "surface" },
      root_markers = { "mix.exs", ".git" },
      settings = {
        elixirLS = {
          dialyzerEnabled = true,
          fetchDeps = false,
          enableTestLenses = false,
          suggestSpecs = true,
        },
      },
    })

    require("mason-lspconfig").setup({
      ensure_installed = ensure_installed,
      -- jdtls is driven per-buffer from ftplugin/java.lua;
      -- rust_analyzer is managed by rustaceanvim.
      automatic_enable = { exclude = { "jdtls", "rust_analyzer" } },
    })
  end,
}
