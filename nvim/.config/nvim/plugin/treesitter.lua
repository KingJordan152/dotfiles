-- Build hook: updates all parsers when an update occurs
-- MUST be defined before `vim.pack.add` call.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

local ts = require("nvim-treesitter")
local indent_ignore_filetypes = {}

-- Ensure the following parsers are immediately installed
ts.install({
  -- These are nice to have instantly
  "vim",
  "lua",
  "javascript",
  "typescript",
  "jsx",
  "tsx",
  "html",
  "css",
  "gitcommit",
  "markdown",
  "yaml",

  -- Misc. (these don't install automatically)
  "markdown_inline",
  "query",
  "styled", -- For styled-components
  "regex", -- For certain pickers
  "diff", -- For diff hover previews
  "latex",
  "jsdoc",
  "luadoc",
  "comment",
}):wait(300000) -- Wait max 5 minutes

-- Computed once (rather than on every `FileType` event), since both lookups are relatively expensive:
-- `get_available` sorts every known parser, and `install` reloads the parser list and scans the install
-- directories even when the parser is already installed.
local utils = require("utils")
local available_languages = utils.Set(ts.get_available())
local installed_languages = utils.Set(require("nvim-treesitter.config").get_installed("parsers"))

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter.setup", {}),
  callback = function(args)
    local buf = args.buf
    local filetype = args.match
    local language = vim.treesitter.language.get_lang(filetype) or filetype

    -- Prevents Treesitter from running on buffers that don't correspond to an available language/parser
    if not available_languages[language] then
      return
    end

    -- Auto-install a language that isn't installed yet
    if not installed_languages[language] then
      ts.install(language):wait(300000) -- Wait max 5 minutes
      installed_languages[language] = true
    end

    -- Enable highlighting
    vim.treesitter.start(buf, language)

    -- Enable indents (only for specific filetypes)
    if not vim.tbl_contains(indent_ignore_filetypes, vim.bo[buf].filetype) then
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
