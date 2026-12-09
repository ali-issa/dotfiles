-- Java / Spring Boot 4 / Gradle stack.
-- jdtls is launched per-buffer from ftplugin/java.lua via start_or_attach().
-- This spec makes nvim-jdtls + spring-boot.nvim available and ensures the
-- non-LSP Mason tools are installed (jdtls and lemminx are handled by
-- mason-lspconfig in lspconfig.lua).
return {
  {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
    dependencies = {
      "mfussenegger/nvim-dap",
      "mason-org/mason.nvim",
    },
    config = function()
      local registry_ok, registry = pcall(require, "mason-registry")
      if not registry_ok then
        return
      end

      local function ensure(pkgs)
        for _, name in ipairs(pkgs) do
          local ok, pkg = pcall(registry.get_package, name)
          if ok and not pkg:is_installed() then
            pkg:install()
          end
        end
      end

      if registry.refresh then
        registry.refresh(function()
          ensure({ "java-debug-adapter", "java-test" })
        end)
      else
        ensure({ "java-debug-adapter", "java-test" })
      end
    end,
  },

  {
    "JavaHello/spring-boot.nvim",
    ft = { "java", "yaml", "jproperties" },
    dependencies = {
      "mfussenegger/nvim-jdtls",
      "ibhagwan/fzf-lua",
    },
    opts = function()
      local mise_java = (vim.env.XDG_DATA_HOME or (vim.env.HOME .. "/.local/share"))
        .. "/mise/installs/java"
      local matches = vim.fn.glob(mise_java .. "/*-25*", false, true)
      table.sort(matches)
      local match = matches[#matches]
      local jdk = match and (vim.uv.fs_realpath(match) or match) or nil
      return {
        java_cmd = jdk and (jdk .. "/bin/java") or nil,
      }
    end,
  },
}
