return {
  "esmuellert/codediff.nvim",
  -- Lazy-load on the command; binaries are downloaded automatically (no build step).
  cmd = "CodeDiff",
  opts = {
    diff = {
      -- Default to inline (single window) instead of side-by-side.
      -- Toggle per-view with `t`, or override per-call with :CodeDiff --side-by-side
      layout = "inline",
    },
  },
}
