-- Leader keys (must be set before lazy.nvim loads)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Disable unused remote providers
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

local options = {
  backup = false,
  clipboard = "unnamedplus",
  cmdheight = 0,
  completeopt = { "menuone", "noselect" },
  conceallevel = 0,
  fileencoding = "utf-8",
  hlsearch = true,
  ignorecase = true,
  mouse = "a",
  pumheight = 10,
  showmode = false,
  showtabline = 2,
  smartcase = true,
  smartindent = true,
  splitbelow = true,
  splitright = true,
  swapfile = false,
  termguicolors = true,
  timeoutlen = 1000,
  undofile = true,
  updatetime = 300,
  writebackup = false,
  expandtab = true,
  shiftwidth = 2,
  tabstop = 2,
  cursorline = true,
  number = true,
  relativenumber = true,
  numberwidth = 2,
  signcolumn = "yes",
  wrap = true,
  linebreak = true,
  textwidth = 80,
  scrolloff = 10,
  sidescrolloff = 8,
  guifont = "monospace:h17",
  termbidi = true,
  guicursor = "n-v-c-sm:block,i-ci-ve:block-blinkwait700-blinkoff400-blinkon250",
  winborder = "rounded",
  fillchars = {
    eob = " ",
  },
  laststatus = 3,
  whichwrap = "<,>,[,],h,l",
  iskeyword = "@,48-57,_,192-255,-",
  foldcolumn = "0",
  foldmethod = "expr",
  foldexpr = "v:lua.vim.treesitter.foldexpr()",
  foldlevelstart = 99,
}

vim.opt.shortmess:append("c")
vim.opt.wildignore:append("docker/tmp/**")

for k, v in pairs(options) do
  vim.opt[k] = v
end
