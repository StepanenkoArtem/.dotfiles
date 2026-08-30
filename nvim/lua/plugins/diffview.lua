-- Git diff explorer for reviewing changes (e.g. edits made by an AI agent).
--
-- Workflow:
--   <leader>gv      toggle Diffview (working tree vs index+HEAD) in its own tabpage
--   <leader>gV      history of the current file
--   inside Diffview:
--     <Tab>/<S-Tab> next/prev changed file       ]c/[c   next/prev hunk (native diff)
--     <leader>e     focus the file panel (right)  <leader>b  hide/show the panel
--     <CR>/o        open the diff for the file under cursor
--     gf            open the real file for editing in the previous tab
--     -             stage/unstage file            X       discard changes of the file
--     q             close the view
return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles", "DiffviewFocusFiles" },
    keys = {
      {
        "<leader>gv",
        function()
          local lib = require("diffview.lib")
          if lib.get_current_view() then
            vim.cmd("DiffviewClose")
          else
            vim.cmd("DiffviewOpen")
          end
        end,
        desc = "Git diff explorer (toggle)",
      },
      { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "Git file history (current file)" },
    },
    opts = function()
      local actions = require("diffview.actions")
      return {
        enhanced_diff_hl = true,
        view = {
          default = { layout = "diff2_horizontal", winbar_info = true },
          merge_tool = { layout = "diff3_mixed", disable_diagnostics = true },
        },
        file_panel = {
          listing_style = "tree",
          win_config = { position = "right", width = 40 },
        },
        keymaps = {
          view = {
            { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } },
            { "n", "<leader>e", actions.focus_files, { desc = "Focus file panel" } },
          },
          file_panel = {
            { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } },
            -- jump back to the diff without <C-w>h
            { "n", "<leader>e", actions.focus_entry, { desc = "Focus current diff" } },
          },
          file_history_panel = {
            { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } },
          },
        },
      }
    end,
  },
}
