return {
  "lukas-reineke/indent-blankline.nvim",
  main = "ibl",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    indent = { char = "│", highlight = "IndentLines" },
    scope = { enabled = false },
    whitespace = {
      highlight = "IndentLines",
      remove_blankline_trail = false,
    },
  },
}
