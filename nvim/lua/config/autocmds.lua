-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here
vim.opt.wrap = false
vim.g.blamer_enabled = true
vim.opt.colorcolumn = "120" -- show vertical line
vim.opt.cursorline = true

-- LazyVim's wrap_spell autocmd forces wrap=true for markdown; visual wrapping
-- misaligns render-markdown.nvim decorations (table borders, heading pills),
-- so turn it back off. Created after LazyVim's autocmd => runs after it and wins.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_markdown_nowrap", { clear = true }),
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.wrap = false
  end,
})

-- Autoformat is off globally (vim.g.autoformat in options.lua); opt Terraform
-- buffers back in. LazyVim checks the buffer-local vim.b.autoformat before the
-- global, so this enables format-on-save (conform -> `terraform fmt`) only here.
-- `tf` is what Neovim assigns to a new/empty *.tf until it is re-detected.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_terraform_autoformat", { clear = true }),
  pattern = { "terraform", "terraform-vars", "tf" },
  callback = function(ev)
    vim.b[ev.buf].autoformat = true
  end,
})

-- Jinja templates get a compound filetype (e.g. `yaml.jinja` for
-- `prometheus.yml.j2`). LazyVim resolves that to the base treesitter language
-- (YAML) for BOTH indent and highlight — but the YAML grammar knows nothing
-- about `{% ... %}` / `{{ ... }}`, so:
--   * indent reflows and flattens the tag lines to column 0, and
--   * highlight leaves every Jinja construct uncoloured while suppressing the
--     jinja.vim regex syntax that HiPhish/jinja.vim ships.
-- So for Jinja buffers: drop the treesitter indentexpr (fall back to plain
-- autoindent), and stop the treesitter highlighter so jinja.vim's regex syntax
-- (YAML + Jinja) loads instead. Deferred via vim.schedule so it runs *after*
-- LazyVim's own FileType handler has set indentexpr / started the TS highlighter.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_jinja_indent", { clear = true }),
  pattern = { "jinja", "*.jinja" },
  callback = function(ev)
    -- Spell: jinja.vim regex syntax (unlike treesitter's `@spell`) doesn't mark
    -- YAML keys / Jinja identifiers as no-spell, so the global `spell=true`
    -- squiggles `scrape_configs`, `hostvars`, `endfor`, … Turn it off here —
    -- window-local, so prose filetypes keep spell. Runs synchronously in the
    -- buffer's window; no set_default race like indentexpr has.
    vim.opt_local.spell = false
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end
      -- Indent: "-1" (not "") so LazyVim's set_default treats it as customised
      -- and won't reapply the treesitter indentexpr; -1 means "keep indent".
      vim.bo[ev.buf].indentexpr = "-1"
      vim.bo[ev.buf].autoindent = true
      -- Highlight: prefer jinja.vim regex syntax over the treesitter YAML parser.
      pcall(vim.treesitter.stop, ev.buf)
      vim.api.nvim_buf_call(ev.buf, function()
        vim.cmd("setlocal syntax=" .. vim.bo[ev.buf].filetype)
      end)
    end)
  end,
})

-- Detect Ansible YAML files
vim.filetype.add({
  pattern = {
    [".*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/handlers/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*%.ya?ml"] = "yaml.ansible",
    [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
    [".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
    [".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
    -- Playbooks kept directly under an ansible/ dir (this project's layout)
    [".*/ansible/.*%.ya?ml"] = "yaml.ansible",
    -- Detect playbooks by content (files with "hosts:" key)
    [".*%.ya?ml"] = {
      function(path, bufnr)
        local content = vim.api.nvim_buf_get_lines(bufnr, 0, 10, false)
        for _, line in ipairs(content) do
          if line:match("^%s*-%s+hosts:") then
            return "yaml.ansible"
          end
        end
      end,
      { priority = 10 },
    },
  },
})

-- Agent-review refresh: external processes (AI agents, scripts) edit the
-- working tree without triggering BufWritePost, and diffview.nvim only
-- watches .git/ — so open buffers and the Diffview panel go stale. When
-- focus returns to nvim (Ghostty forwards focus events) or the cursor
-- idles, re-check file mtimes and refresh Diffview if one is open.
-- DiffviewRefresh redraws the panel, which flickers — so run it only when
-- `git status --porcelain` output actually changed since the last check
-- (async, off the UI thread). Plain checktime is cheap and always runs.
local agent_refresh_status = nil
local agent_refresh_busy = false
vim.api.nvim_create_autocmd({ "FocusGained", "TermLeave", "CursorHold" }, {
  group = vim.api.nvim_create_augroup("user_agent_refresh", { clear = true }),
  callback = function()
    if vim.fn.getcmdwintype() ~= "" then
      return
    end
    vim.cmd("silent! checktime")
    local ok, lib = pcall(require, "diffview.lib")
    if not (ok and lib.get_current_view()) or agent_refresh_busy then
      return
    end
    agent_refresh_busy = true
    vim.system(
      { "git", "status", "--porcelain" },
      { text = true },
      vim.schedule_wrap(function(res)
        agent_refresh_busy = false
        if res.code ~= 0 or res.stdout == agent_refresh_status then
          return
        end
        agent_refresh_status = res.stdout
        if lib.get_current_view() then
          vim.cmd("silent! DiffviewRefresh")
        end
      end)
    )
  end,
})
