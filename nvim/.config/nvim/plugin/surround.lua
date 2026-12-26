vim.pack.add({ "https://github.com/kylechui/nvim-surround" })

require("nvim-surround").setup({
  move_cursor = "sticky",
  aliases = {
    ["c"] = "`", -- `Code`
  },
  surrounds = {
    -- Generics
    ["g"] = {
      add = function()
        local result = require("nvim-surround.config").get_input("Enter the generic type: ")
        if result then
          return { { result .. "<" }, { ">" } }
        end
      end,
      find = "%w+%b<>",
      delete = "^(%w+<)().-(>)()",
      change = {
        target = "^(%w+)().-()()",
        replacement = function()
          local result = require("nvim-surround.config").get_input("Enter the generic type: ")
          if result then
            return { { result }, { "" } }
          end
        end,
      },
      label = "Generic<...>",
    },

    -- Markdown Formatting
    ["S"] = {
      label = "Strong (**Bold**)",
      add = { "**", "**" },
      find = "%*%*.-%*%*",
      delete = "^(%*%*)().-(%*%*)()$",
    },
    ["e"] = {
      label = "Emphasis (_Italics_)",
      add = { "_", "_" },
      find = "_.-_",
      delete = "^(_)().-(_)()$",
    },
    ["x"] = {
      label = "~~Strikethrough~~",
      add = { "~~", "~~" },
      find = "~~.-~~",
      delete = "^(~~)().-(~~)()$",
    },
    ["h"] = {
      label = "==Highlight==",
      add = { "==", "==" },
      find = "==.-==",
      delete = "^(==)().-(==)()$",
    },
    ["u"] = {
      label = "<u>Underline</u>",
      add = { "<u>", "</u>" },
      find = "<u>.-</u>",
      delete = "^(<u>)().-(</u>)()$",
    },
    ["k"] = {
      label = "<kbd>Key Sequence</kbd>",
      add = { "<kbd>", "</kbd>" },
      find = "<kbd>.-</kbd>",
      delete = "^(<kbd>)().-(</kbd>)()$",
    },
  },
})
