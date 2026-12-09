-- Per-buffer jdtls launch for Java 25 / Spring Boot 4 / Gradle.
-- Loaded automatically by Neovim when a `java` filetype buffer is opened.

local ok_jdtls, jdtls = pcall(require, "jdtls")
if not ok_jdtls then
  vim.notify("nvim-jdtls not available", vim.log.levels.WARN)
  return
end

-- Mason 2.x removed Package:get_install_path(); packages always live at
-- $MASON/packages/<name>, so construct the path directly.
local mason_root = vim.fn.stdpath("data") .. "/mason/packages/"
local function mason_pkg_path(name)
  local path = mason_root .. name
  if vim.uv.fs_stat(path) then return path end
end

local jdtls_dir = mason_pkg_path("jdtls")
if not jdtls_dir then
  vim.schedule(function()
    vim.notify("jdtls not installed; run :MasonInstall jdtls", vim.log.levels.ERROR)
  end)
  return
end

-- mise-managed JDKs. Java 25 LTS is used for both the jdtls runtime and the
-- project compile target. Older runtimes are auto-registered if present.
local java_candidates = (vim.env.XDG_DATA_HOME or (vim.env.HOME .. "/.local/share"))
  .. "/mise/installs/java"

local function find_jdk(major)
  local matches = vim.fn.glob(java_candidates .. "/*-" .. major .. "*", false, true)
  table.sort(matches)
  local match = matches[#matches] -- newest patch version
  return match and (vim.uv.fs_realpath(match) or match) or nil
end

local jdk25 = find_jdk("25")
local jdk21 = find_jdk("21")
local jdk17 = find_jdk("17")

local server_jdk = jdk25 or jdk21
if not server_jdk then
  vim.notify("No JDK >= 21 found in " .. java_candidates, vim.log.levels.ERROR)
  return
end

local runtimes = {}
if jdk17 then table.insert(runtimes, { name = "JavaSE-17", path = jdk17 }) end
if jdk21 then table.insert(runtimes, { name = "JavaSE-21", path = jdk21 }) end
if jdk25 then table.insert(runtimes, { name = "JavaSE-25", path = jdk25, default = true }) end

-- Root: prefer the composite-build root for multi-module Gradle.
local root_markers = {
  "settings.gradle.kts", "settings.gradle",
  "gradlew", "mvnw", "pom.xml", ".git",
}
local root_dir = vim.fs.root(0, root_markers)
  or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h")

local project_name = vim.fn.fnamemodify(root_dir, ":p:h:t")
local workspace_dir = vim.fn.stdpath("cache") .. "/jdtls/" .. project_name

local launcher = vim.fn.glob(jdtls_dir .. "/plugins/org.eclipse.equinox.launcher_*.jar")
local os_config = "config_"
  .. (vim.fn.has("mac") == 1 and "mac"
    or vim.fn.has("unix") == 1 and "linux"
    or "win")

-- Debug + test bundles. java-debug-adapter exposes the DAP server; java-test
-- exposes test-runner extensions. nvim-jdtls auto-registers the `java` DAP
-- adapter with nvim-dap when java-debug-adapter is in init_options.bundles.
local bundles = {}
local jdebug = mason_pkg_path("java-debug-adapter")
if jdebug then
  vim.list_extend(
    bundles,
    vim.split(vim.fn.glob(jdebug .. "/extension/server/com.microsoft.java.debug.plugin-*.jar", true), "\n")
  )
end
local jtest = mason_pkg_path("java-test")
if jtest then
  local excluded = {
    ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
    ["jacocoagent.jar"] = true,
  }
  for _, jar in ipairs(vim.split(vim.fn.glob(jtest .. "/extension/server/*.jar", true), "\n")) do
    if jar ~= "" and not excluded[vim.fn.fnamemodify(jar, ":t")] and not vim.fn.fnamemodify(jar, ":t"):match("^org%.objectweb%.asm") then
      table.insert(bundles, jar)
    end
  end
end

-- Spring Boot LS extensions (sourced from VS Code Spring Boot extension via
-- spring-boot.nvim). Silently skipped if the extension isn't installed.
local ok_spring, spring_boot = pcall(require, "spring_boot")
if ok_spring then
  local ok_ext, extensions = pcall(spring_boot.java_extensions)
  if ok_ext and type(extensions) == "table" then
    vim.list_extend(bundles, extensions)
  end
end

local ok_blink, blink = pcall(require, "blink.cmp")
local capabilities = ok_blink and blink.get_lsp_capabilities()
  or vim.lsp.protocol.make_client_capabilities()
capabilities.workspace = capabilities.workspace or {}
capabilities.workspace.configuration = true
capabilities.textDocument.completion.completionItem.snippetSupport = true

local config = {
  name = "jdtls",
  cmd = {
    server_jdk .. "/bin/java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=false",
    "-Dlog.level=WARN",
    "-Xmx4G",
    "-Djava.import.generatesMetadataFilesAtProjectRoot=false",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    "-jar", launcher,
    "-configuration", jdtls_dir .. "/" .. os_config,
    "-data", workspace_dir,
  },
  root_dir = root_dir,
  capabilities = capabilities,

  settings = {
    java = {
      eclipse = { downloadSources = true },
      maven = { downloadSources = true },
      implementationsCodeLens = { enabled = true },
      referencesCodeLens = { enabled = true },
      references = { includeDecompiledSources = true },
      signatureHelp = { enabled = true },
      completion = {
        favoriteStaticMembers = {
          "org.junit.jupiter.api.Assertions.*",
          "org.junit.jupiter.api.Assumptions.*",
          "org.mockito.Mockito.*",
          "org.mockito.ArgumentMatchers.*",
          "org.assertj.core.api.Assertions.*",
        },
        importOrder = { "java", "jakarta", "javax", "com", "org" },
      },
      sources = {
        organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
      },
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = runtimes,
      },
      -- google-java-format owns formatting via conform; disable jdtls formatter
      -- to avoid double-format on save.
      format = { enabled = false },
    },
  },

  init_options = {
    bundles = bundles,
    extendedClientCapabilities = vim.tbl_deep_extend(
      "force",
      jdtls.extendedClientCapabilities,
      { resolveAdditionalTextEditsSupport = true }
    ),
  },

  on_attach = function(_, bufnr)
    -- jdtls-specific actions; generic LSP keymaps come from the LspAttach
    -- autocmd in lua/plugins/lspconfig.lua.
    local map = vim.keymap.set
    local opts = { buffer = bufnr, silent = true }

    map("n", "<A-o>", jdtls.organize_imports, vim.tbl_extend("force", opts, { desc = "Java: organize imports" }))
    map("n", "crv", jdtls.extract_variable, vim.tbl_extend("force", opts, { desc = "Java: extract variable" }))
    map("v", "crv", function() jdtls.extract_variable(true) end, vim.tbl_extend("force", opts, { desc = "Java: extract variable" }))
    map("n", "crc", jdtls.extract_constant, vim.tbl_extend("force", opts, { desc = "Java: extract constant" }))
    map("v", "crc", function() jdtls.extract_constant(true) end, vim.tbl_extend("force", opts, { desc = "Java: extract constant" }))
    map("v", "crm", function() jdtls.extract_method(true) end, vim.tbl_extend("force", opts, { desc = "Java: extract method" }))

    map("n", "<leader>df", jdtls.test_class, vim.tbl_extend("force", opts, { desc = "Java: test class" }))
    map("n", "<leader>dn", jdtls.test_nearest_method, vim.tbl_extend("force", opts, { desc = "Java: test nearest method" }))

    -- Spring Boot LS commands (no-op if spring-boot.nvim/extensions missing).
    if ok_spring and spring_boot.init_lsp_commands then
      pcall(spring_boot.init_lsp_commands)
    end
  end,
}

jdtls.start_or_attach(config)
