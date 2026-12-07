return {
  "williamboman/mason.nvim",
  priority = 100, -- Load earlier
  config = function()
    require("mason").setup()
  end,
}
