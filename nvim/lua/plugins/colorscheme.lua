return {
  {
    "rktjmp/lush.nvim",
    lazy = true,
  },
  {
    dir = vim.fn.stdpath("config") .. "/lua/themes/logiclore",
    name = "logiclore",
    lazy = false,
    priority = 1000,
    dependencies = { "rktjmp/lush.nvim" },
    config = function(plugin)
      pcall(vim.cmd.colorscheme, plugin.name)
    end,
  },
}
