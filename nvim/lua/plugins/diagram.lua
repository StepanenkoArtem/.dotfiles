return {
  -- Render images inside the buffer via Kitty's graphics protocol (Ghostty supports it).
  -- Uses the magick_cli processor so no luarocks/magick rock build is needed.
  {
    "3rd/image.nvim",
    build = false, -- don't build the magick rock (we use magick_cli)
    ft = { "markdown", "vimwiki", "norg" },
    opts = {
      backend = "kitty",
      -- Ghostty draws nothing with the default "normal" method (absolute
      -- placement + z-index): space gets reserved but no pixels appear.
      -- Unicode placeholders anchor the image to the text grid, which Ghostty
      -- implements reliably.
      kitty_method = "unicode-placeholders",
      processor = "magick_cli",
      integrations = {
        markdown = {
          enabled = true,
          clear_in_insert_mode = false,
          only_render_image_at_cursor = false,
          filetypes = { "markdown", "vimwiki" },
        },
      },
      max_width_window_percentage = 80,
      max_height_window_percentage = 80,
    },
  },

  -- Render Mermaid (and other) diagram code blocks to images via image.nvim.
  -- Auto-renders on InsertLeave / BufWinEnter / TextChanged for markdown buffers.
  {
    "3rd/diagram.nvim",
    dependencies = { "3rd/image.nvim" },
    ft = { "markdown", "norg" },
    -- opts is a function so requiring the integration module happens at load
    -- time (after the plugin is installed), not during spec evaluation.
    opts = function()
      return {
        integrations = {
          require("diagram.integrations.markdown"),
        },
        renderer_options = {
          -- "dark" theme = light edges/arrows + light text, readable on the
          -- near-black Ghostty background. "forest" drew black edges that
          -- vanished against the dark terminal.
          mermaid = {
            theme = "dark",
            background = "transparent",
            scale = 2,
          },
        },
      }
    end,
    keys = {
      {
        "<leader>dd",
        function()
          local diagram = require("diagram")
          local bufnr = vim.api.nvim_get_current_buf()
          local md = require("diagram.integrations.markdown")
          local diagrams = md.query_buffer_diagrams(bufnr)
          if #diagrams == 0 then
            vim.notify("No diagram blocks in this buffer", vim.log.levels.WARN)
            return
          end
          -- show_diagram_hover() only opens a diagram under the cursor. If the
          -- cursor isn't inside a block, jump into the first one so the keymap
          -- works from anywhere in the file.
          local row = vim.api.nvim_win_get_cursor(0)[1] - 1
          local inside = false
          for _, d in ipairs(diagrams) do
            if row >= d.range.start_row and row <= d.range.end_row then
              inside = true
              break
            end
          end
          if not inside then
            vim.api.nvim_win_set_cursor(0, { diagrams[1].range.start_row + 1, 0 })
          end
          diagram.show_diagram_hover()
        end,
        mode = "n",
        ft = { "markdown", "norg" },
        desc = "Show diagram in new tab",
      },
    },
  },
}
