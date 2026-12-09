return {
  "akinsho/bufferline.nvim",
  lazy = false,
  priority = 900,
  opts = {
    options = {
      numbers = "none",
      close_command = "Bdelete! %d",
      right_mouse_command = "Bdelete! %d",
      left_mouse_command = "buffer %d",
      middle_mouse_command = nil,
      indicator = { style = "none" },
      buffer_close_icon = "",
      modified_icon = "●",
      close_icon = "",
      left_trunc_marker = "",
      right_trunc_marker = "",
      max_name_length = 30,
      max_prefix_length = 30,
      tab_size = 21,
      diagnostics = false,
      diagnostics_update_in_insert = false,
      offsets = {
        {
          filetype = "NvimTree",
          text = "",
          separator = true,
          highlight = "Normal",
        },
      },
      show_buffer_icons = false,
      show_buffer_close_icons = false,
      show_close_icon = false,
      show_tab_indicators = false,
      persist_buffer_sort = true,
      separator_style = "thin",
      enforce_regular_tabs = true,
      always_show_bufferline = true,
    },
    highlights = {
      fill = {
        bg = { attribute = "bg", highlight = "Normal" },
      },
      background = {
        bg = { attribute = "bg", highlight = "Normal" },
      },
      buffer = {
        bg = { attribute = "bg", highlight = "Normal" },
      },
      separator_visible = {
        bg = { attribute = "bg", highlight = "Normal" },
        fg = { attribute = "bg", highlight = "Normal" },
      },
      tab_separator = {
        bg = { attribute = "bg", highlight = "Normal" },
        fg = { attribute = "fg", highlight = "WinSeparator" },
      },
      buffer_visible = {
        bg = { attribute = "bg", highlight = "Normal" },
        fg = { attribute = "fg", highlight = "Comment" },
      },
      offset_separator = {
        bg = { attribute = "bg", highlight = "Normal" },
        fg = { attribute = "fg", highlight = "WinSeparator" },
      },
      tab_separator_selected = {
        bg = { attribute = "bg", highlight = "Normal" },
        fg = { attribute = "fg", highlight = "WinSeparator" },
      },
      buffer_selected = {
        italic = false,
      },
      modified = {
        bg = { attribute = "bg", highlight = "Normal" },
      },
      modified_visible = {
        bg = { attribute = "bg", highlight = "Comment" },
      },
      modified_selected = {
        bg = { attribute = "bg", highlight = "Normal" },
      },
      separator = {
        bg = { attribute = "bg", highlight = "Normal" },
        fg = { attribute = "fg", highlight = "WinSeparator" },
      },
    },
  },
}
