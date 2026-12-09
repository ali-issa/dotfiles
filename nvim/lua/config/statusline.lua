local M = {}
local H = {} -- Internal helper functions

-- Cache for repository information:
-- Key: Repository root path
-- Value: { branch = string|nil, last_update = number, is_updating = boolean }
local git_cache = {}
local CACHE_TIMEOUT = 10

local current_buf_repo_root = nil
local current_bufnr = -1
local find_git_root_memo = {}

H.find_git_root = function(start_dir)
  if find_git_root_memo[start_dir] ~= nil then
    return find_git_root_memo[start_dir] or nil
  end

  local root = vim.fs.root(start_dir, ".git")
  find_git_root_memo[start_dir] = root or false
  return root
end

H.clear_git_root_memo = function()
  find_git_root_memo = {}
end

H.update_git_branch_async = function(repo_root)
  if not git_cache[repo_root] then
    git_cache[repo_root] = { branch = nil, last_update = 0, is_updating = false }
  end
  local repo_info = git_cache[repo_root]

  if repo_info.is_updating then
    return
  end

  local current_time = os.time()
  if repo_info.branch and (current_time - repo_info.last_update < CACHE_TIMEOUT) then
    return
  end

  repo_info.is_updating = true

  vim.system(
    { "git", "-C", repo_root, "rev-parse", "--abbrev-ref", "HEAD" },
    { text = true },
    function(obj)
      repo_info.is_updating = false
      repo_info.last_update = os.time()

      local new_branch = nil
      if obj.code == 0 and obj.stdout and obj.stdout ~= "" then
        new_branch = " " .. vim.trim(obj.stdout) .. " "
      end

      if repo_info.branch ~= new_branch then
        repo_info.branch = new_branch
        vim.schedule(function()
          vim.cmd("redrawstatus")
        end)
      end
    end
  )
end

H.get_current_buf_repo_root = function()
  local bufnr = vim.api.nvim_get_current_buf()
  if bufnr ~= current_bufnr then
    current_buf_repo_root = nil
    current_bufnr = bufnr
    H.clear_git_root_memo()
  end

  if current_buf_repo_root ~= nil then
    if current_buf_repo_root == "" or vim.fn.isdirectory(current_buf_repo_root) == 1 then
      return current_buf_repo_root
    end
    current_buf_repo_root = nil
  end

  local file_path = vim.fn.expand("%:p")
  local repo_root = nil
  if file_path and file_path ~= "" then
    local file_dir = vim.fn.fnamemodify(file_path, ":h")
    if vim.fn.isdirectory(file_dir) == 1 then
      repo_root = H.find_git_root(file_dir)
    end
  else
    local cwd = vim.uv.cwd()
    if cwd and vim.fn.isdirectory(cwd) == 1 then
      repo_root = H.find_git_root(cwd)
    end
  end

  current_buf_repo_root = repo_root or ""
  return current_buf_repo_root
end

H.request_git_update = function()
  local repo_root = H.get_current_buf_repo_root()
  if repo_root and repo_root ~= "" then
    H.update_git_branch_async(repo_root)
  end
end

H.get_cached_git_branch = function()
  local repo_root = H.get_current_buf_repo_root()
  if repo_root and repo_root ~= "" and git_cache[repo_root] then
    return git_cache[repo_root].branch or ""
  end
  return ""
end

local mode_map = {
  ["n"] = "NORMAL",
  ["no"] = "OP-PENDING",
  ["nov"] = "OP-PENDING",
  ["noV"] = "OP-PENDING",
  ["no\22"] = "OP-PENDING",
  ["niI"] = "NORMAL",
  ["niR"] = "NORMAL",
  ["niV"] = "NORMAL",
  ["nt"] = "NORMAL",
  ["v"] = "VISUAL",
  ["V"] = "V-LINE",
  ["\22"] = "V-BLOCK",
  ["s"] = "SELECT",
  ["S"] = "S-LINE",
  ["\19"] = "S-BLOCK",
  ["i"] = "INSERT",
  ["ic"] = "INSERT",
  ["ix"] = "INSERT",
  ["R"] = "REPLACE",
  ["Rc"] = "REPLACE",
  ["Rx"] = "REPLACE",
  ["Rv"] = "V-REPLACE",
  ["Rvc"] = "V-REPLACE",
  ["Rvx"] = "V-REPLACE",
  ["c"] = "COMMAND",
  ["cv"] = "VIM EX",
  ["ce"] = "EX",
  ["r"] = "PROMPT",
  ["rm"] = "MORE",
  ["r?"] = "CONFIRM",
  ["!"] = "SHELL",
  ["t"] = "TERMINAL",
}

H.get_mode = function()
  local mode_code = vim.fn.mode(true)
  return " " .. (mode_map[mode_code] or mode_code):upper() .. " "
end

H.get_file_info = function()
  return "%<%f%m%r%w%h"
end

H.get_filetype = function()
  local ft = vim.bo.filetype
  return ft == "" and "no ft" or ft
end

local fileformats = {
  unix = "LF",
  dos = "CRLF",
  mac = "CR",
}

H.get_fileformat = function()
  return fileformats[vim.bo.fileformat] or vim.bo.fileformat
end

H.get_fileencoding = function()
  local enc = vim.bo.fileencoding
  return enc == "" and vim.o.encoding or enc
end

function M.get_statusline()
  local statusline = "%#StatusLineMode#"
    .. H.get_mode()
    .. "%#StatusLineModeDiv#%#StatusLine#"

  local branch = H.get_cached_git_branch()
  if branch ~= "" then
    statusline = statusline .. "%#StatusLineGit# " .. branch .. " %#StatusLine#"
  end

  statusline = statusline
    .. "%#StatusLineFile# "
    .. H.get_file_info()
    .. " %#StatusLine#"
    .. "%="
    .. "%#StatusLineInfo# "
    .. H.get_filetype()
    .. "  "
    .. H.get_fileencoding()
    .. "  "
    .. H.get_fileformat()
    .. " "
    .. "%#StatusLinePosition# %l:%c %P %% "

  return statusline
end

function M.setup()
  vim.opt.statusline = "%!v:lua.require('config.statusline').get_statusline()"

  local group = vim.api.nvim_create_augroup("MyStatuslineGit", { clear = true })

  vim.api.nvim_create_autocmd(
    { "BufEnter", "FocusGained", "BufWritePost", "TermLeave" },
    {
      group = group,
      callback = H.request_git_update,
      desc = "Request git status update",
    }
  )

  vim.api.nvim_create_autocmd("DirChanged", {
    group = group,
    callback = function()
      H.clear_git_root_memo()
      H.request_git_update()
    end,
    desc = "Handle directory change for git status",
  })

  vim.schedule(H.request_git_update)
end

return M
