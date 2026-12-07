return {
  "stevearc/conform.nvim",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local conform = require("conform")

    -- oxfmt self-gates on .oxfmtrc.{json,jsonc} via its built-in cwd; prettier runs as fallback.
    local oxfmt_or_prettier = { "oxfmt", "prettier", stop_after_first = true }

    conform.setup({
      formatters_by_ft = {
        javascript = oxfmt_or_prettier,
        typescript = oxfmt_or_prettier,
        javascriptreact = oxfmt_or_prettier,
        typescriptreact = oxfmt_or_prettier,
        svelte = { "prettier" },
        css = { "prettier" },
        html = { "prettier" },
        json = oxfmt_or_prettier,
        yaml = { "prettier" },
        markdown = { "prettier" },
        graphql = { "prettier" },
        liquid = { "prettier" },
        lua = { "stylua" },
        python = { "isort", "black" },
        kotlin = { "ktlint" },
        elixir = { "mix" },
        eelixir = { "mix" },
        heex = { "mix" },
        java = { "palantir_java_format" },
        -- conform's dart_format runs `dart format $FILENAME` (stdin=false) so it
        -- picks up the project's analysis_options.yaml (formatter.page_width).
        dart = { "dart_format" },
      },
      formatters = {
        -- palantir-java-format native binary, installed to ~/.local/bin/.
        -- The --palantir flag selects 4-space indent / Palantir style — matches
        -- the Spotless `palantirJavaFormat()` config in the Fleet project.
        -- Mason doesn't ship this package; binary downloaded from Maven Central:
        --   com.palantir.javaformat:palantir-java-format-native:nativeImage-macos_aarch64
        palantir_java_format = {
          command = "palantir-java-format",
          args = { "--palantir", "-" },
          stdin = true,
        },
      },
      format_on_save = {
        lsp_fallback = true,
        async = false,
        timeout_ms = 3000,
      },
    })

    vim.keymap.set({ "n", "v" }, "<leader>fm", function()
      conform.format({
        lsp_fallback = true,
        async = false,
        timeout_ms = 3000,
      })
    end, { desc = "Format file or range (in visual mode)" })
  end,
}
