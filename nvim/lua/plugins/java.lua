-- Java / Spring Boot 4 / Gradle stack.
-- jdtls is launched per-buffer from ftplugin/java.lua via start_or_attach().
-- This spec just makes nvim-jdtls + spring-boot.nvim available and ensures the
-- non-LSP Mason tools are installed (jdtls and lemminx are handled by
-- mason-lspconfig in lspconfig.lua).
return {
  {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
    dependencies = {
      "mfussenegger/nvim-dap",
      "williamboman/mason.nvim",
    },
    config = function()
      local registry_ok, registry = pcall(require, "mason-registry")
      if not registry_ok then return end

      local function ensure(pkgs)
        for _, name in ipairs(pkgs) do
          local ok, pkg = pcall(registry.get_package, name)
          if ok and not pkg:is_installed() then
            pkg:install()
          end
        end
      end

      -- google-java-format intentionally NOT in this list:
      -- it crashes on JDK 25 (JCTree$JCAnyPattern NoClassDefFoundError).
      -- palantir-java-format native binary is installed manually to ~/.local/bin/
      -- (Mason doesn't ship it) and consumed via conform.lua.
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
      -- Spring Boot LS (from VS Code extension v2.1.2+) is compiled with Java
      -- 21+. Without java_cmd, spring-boot.nvim discovers any `java` on PATH
      -- and may pick up an older system JDK (e.g. /Library/Java/.../corretto-17),
      -- causing UnsupportedClassVersionError. Pin to mise's Java 25.
      local mise_java = (vim.env.XDG_DATA_HOME or (vim.env.HOME .. "/.local/share"))
        .. "/mise/installs/java"
      local matches = vim.fn.glob(mise_java .. "/*-25*", false, true)
      table.sort(matches)
      local match = matches[#matches]
      local jdk = match and ((vim.uv or vim.loop).fs_realpath(match) or match) or nil
      return {
        java_cmd = jdk and (jdk .. "/bin/java") or nil,
      }
    end,
  },
}
