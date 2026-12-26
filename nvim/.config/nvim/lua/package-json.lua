---Owns the state of the `package.json` file in the current working directory.
---
---The file is initially read on first access and re-read whenever it changes on disk or
---the working directory changes.
---
---Consumers that derive data from `package.json` can compare `version()` against a stored
---value to determine whether that data is stale; it increments every time the file is (re)read.
local M = {}

local utils = require("utils")
local initialized = false
local version = 0

---@type table|nil
local data = nil

---@type uv.uv_fs_event_t|nil
local watcher = nil

---Returns the path to `package.json` in the current working directory, or `nil` if it isn't readable.
---@return string|nil
local function get_path()
  local path = vim.fs.joinpath(vim.fn.getcwd(), "package.json")
  return vim.fn.filereadable(path) == 1 and path or nil
end

---Stops watching the current `package.json` (if one is being watched).
local function unwatch()
  if watcher and not watcher:is_closing() then
    watcher:stop()
    watcher:close()
  end

  watcher = nil
end

---Re-reads `package.json` from the current working directory and bumps the version.
local function read()
  local path = get_path()
  data = path and utils.read_json(path) or nil
  version = version + 1
end

---Watches `package.json` (if it exists) and re-reads it whenever it changes.
---For example, this runs when a package is installed via `npm`.
local function watch()
  unwatch()

  local path = get_path()
  if not path then
    return
  end

  watcher = utils.watch_file(path, function(_, events)
    -- Files are saved in different ways on different OS's
    if (utils.is_linux and events.change) or (utils.is_mac and events.rename) then
      read()
    end

    -- Must create a new watcher, otherwise changes to `package.json` will only be noticed once.
    -- This happens because editors replace files when saving them.
    -- For more info, see https://unix.stackexchange.com/questions/188873/using-inotifywait-along-with-vim.
    watch()
  end)
end

---Reads and starts watching `package.json` the first time it's needed.
local function init()
  if initialized then
    return
  end

  initialized = true
  read()
  watch()

  vim.api.nvim_create_autocmd("DirChanged", {
    desc = "Re-read and re-watch `package.json` from the new working directory",
    group = vim.api.nvim_create_augroup("package_json", {}),
    callback = function()
      read()
      watch()
    end,
  })
end

---Returns the parsed contents of `package.json` in the current working directory,
---or `nil` if it doesn't exist (or couldn't be parsed).
---@return table|nil
function M.get()
  init()
  return data
end

---Returns a number that increments every time `package.json` is (re)read.
---@return integer
function M.version()
  init()
  return version
end

return M
