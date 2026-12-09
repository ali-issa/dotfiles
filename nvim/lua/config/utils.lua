local M = {}

--- Delete a buffer without closing any windows displaying it (replaces bufdelete.nvim).
---@param bufnr? integer Buffer number (0 or nil for current buffer)
---@param force? boolean Force deletion even if modified
function M.bufdelete(bufnr, force)
  bufnr = (not bufnr or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  if not force and vim.bo[bufnr].modified then
    vim.notify("No write since last change (use :Bdelete! to force)", vim.log.levels.WARN)
    return
  end

  local wins = vim.fn.win_findbuf(bufnr)
  local listed = vim.tbl_filter(function(b)
    return b ~= bufnr and vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted
  end, vim.api.nvim_list_bufs())

  local alt = vim.fn.bufnr("#")
  local target
  if alt > 0 and alt ~= bufnr and vim.api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
    target = alt
  elseif #listed > 0 then
    target = listed[#listed]
  end

  for _, win in ipairs(wins) do
    if vim.api.nvim_win_is_valid(win) then
      if not target then
        target = vim.api.nvim_create_buf(true, false)
      end
      vim.api.nvim_win_set_buf(win, target)
    end
  end

  if vim.api.nvim_buf_is_valid(bufnr) then
    pcall(vim.api.nvim_buf_delete, bufnr, { force = force or false })
  end
end

--- Collect diagnostics to quickfix list by severity
---@param severity? vim.diagnostic.Severity
function M.collect_diagnostics(severity)
  vim.diagnostic.setqflist({ severity = severity })
end

--- Open all git dirty/changed files as buffers
function M.open_git_dirty_files()
  local obj = vim.system({ "git", "status", "--porcelain" }, { text = true }):wait()
  if obj.code ~= 0 then
    vim.notify("Failed to run git status", vim.log.levels.ERROR)
    return
  end

  local result = obj.stdout or ""
  if result == "" then
    vim.notify("No git changes found", vim.log.levels.INFO)
    return
  end

  local current_buf = vim.api.nvim_get_current_buf()
  local count = 0
  local opened_bufs = {}

  for line in result:gmatch("[^\n]+") do
    local status = line:sub(1, 2)
    local file = line:sub(4):gsub('^"(.*)"$', "%1")

    -- Skip deleted files (D in either position)
    if not status:match("D") and vim.fn.filereadable(file) == 1 then
      vim.cmd("edit " .. vim.fn.fnameescape(file))
      table.insert(opened_bufs, vim.api.nvim_get_current_buf())
      count = count + 1
    end
  end

  -- Trigger FileType autocmd for each opened buffer to attach LSP
  for _, bufnr in ipairs(opened_bufs) do
    if vim.api.nvim_buf_is_valid(bufnr) then
      vim.api.nvim_buf_call(bufnr, function()
        vim.cmd("doautocmd FileType")
      end)
    end
  end

  -- Return to original buffer if still valid
  if vim.api.nvim_buf_is_valid(current_buf) and vim.bo[current_buf].buflisted then
    vim.api.nvim_set_current_buf(current_buf)
  end

  -- Refresh NvimTree to update diagnostic icons
  local ok, nvim_tree_api = pcall(require, "nvim-tree.api")
  if ok then
    nvim_tree_api.tree.reload()
  end

  vim.notify("Opened " .. count .. " git dirty files", vim.log.levels.INFO)
end

--- Copy all open buffer paths with @ prefix to clipboard (for Claude Code)
function M.copy_buffer_paths()
  local buffers = vim.fn.getbufinfo({ buflisted = 1 })
  local paths = {}
  for _, buf in ipairs(buffers) do
    if buf.name ~= "" then
      local path = vim.fn.fnamemodify(buf.name, ":.")
      table.insert(paths, "@" .. path)
    end
  end
  local result = table.concat(paths, "\n")
  vim.fn.setreg("+", result)
  vim.notify("Copied " .. #paths .. " buffer paths", vim.log.levels.INFO)
end

return M
