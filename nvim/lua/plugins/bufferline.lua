return {
  "akinsho/bufferline.nvim",
  version = "*",
  dependencies = "nvim-tree/nvim-web-devicons",
  config = function()
    require("bufferline").setup({
      highlights = {
        buffer_selected = {
          fg = "#ffffff",
        },

        modified_selected = {
          fg = "#ffffff",
        },

        modified = {
          fg = "#979da9",
        },

        modified_visible = {
          fg = "#979da9",
        },
      },

      options = {
        buffer_close_icon = "\u{274c}\u{fe0e}",
        close_icon = "\u{274c}\u{fe0e}",
        style_preset = {
          require("bufferline").style_preset.no_italic,
          require("bufferline").style_preset.no_bold,
        },

        separator_style = "slant",
        diagnostics_indicator = function(count, level)
          local icon = level:match("error") and "\u{274c}\u{fe0e}" or "\u{2757}\u{fe0e}"

          return " " .. icon .. count
        end,
      },
    })
  end,
}
