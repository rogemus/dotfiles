-- ─── Search options ───────────────────────────────────────────────
local base_fd = {
  "--type f",
  "--color never",
  "--hidden",
  "--exclude .git",
}
local base_rg = {
  "--column",
  "--line-number",
  "--no-heading",
  "--color=always",
  "--smart-case",
  "--max-columns=4096",
  "--glob !yarn.lock",
  "--glob !.yarn/*",
  "--glob !common/.yarn/*",
  "--glob !.git/*",
}

local ignore_tests = true
local test_globs = {
  "*.spec.ts",
  "*.spec.tsx",
  "*.spec.js",
  "*.test.ts",
  "*.test.tsx",
  "*.po.ts",
  "*.assertion.ts",
}

local function search_opts()
  local fd, rg = vim.deepcopy(base_fd), vim.deepcopy(base_rg)
  if ignore_tests then
    for _, glob in ipairs(test_globs) do
      table.insert(fd, "--exclude '" .. glob .. "'")
      table.insert(rg, "--glob '!" .. glob .. "'")
    end
  end
  return { fd_opts = table.concat(fd, " "), rg_opts = table.concat(rg, " ") }
end

local function toggle_tests()
  ignore_tests = not ignore_tests
  vim.notify("FZF test files: " .. (ignore_tests and "ignored" or "shown"), vim.log.levels.INFO)
end

-- ─── Setup ────────────────────────────────────────────────────────
local opts = {
  files = {
    path_shorten = 6,
    formatter = "path.filename_first",
    fd_opts = table.concat(base_fd, " "),
  },
  grep = {
    rg_opts = table.concat(base_rg, " "),
    git_icons = true,
    no_ignore = false,
    hidden = true,
  },
  buffers = {
    formatter = "path.filename_first",
    sort_lastused = true,
    show_unlisted = false,
    cwd_only = true,
  },
  oldfiles = {
    formatter = "path.filename_first",
    cwd_only = true,
  },
  diagnostics = {
    severity_only = vim.diagnostic.severity.ERROR,
  },
  fzf_opts = {
    ["--ansi"] = "",
    ["--prompt"] = "❯ ",
    ["--pointer"] = "▶",
    ["--marker"] = "✓",
    ["--info"] = "inline",
  },
}

local M = {}

-- Add fzf-lua to 'runtimepath' and configure it on first use, returns the module
function M.get()
  require("rogemus.lazy").once("fzf-lua", { "fzf-lua" }, function()
    local actions = require("fzf-lua").actions
    -- A plain table replaces the defaults, so extend them to keep enter and the alt-* keys
    opts.actions = {
      files = vim.tbl_extend("force", require("fzf-lua.defaults").defaults.actions.files, {
        ["ctrl-s"] = actions.file_vsplit,
        ["ctrl-v"] = actions.file_vsplit,
        ["ctrl-t"] = actions.file_tabedit,
        -- Add to the quickfix list and keep the picker open
        ["alt-q"] = {
          fn = function(selected, o)
            local items = {}
            for _, entry in ipairs(selected) do
              local file = require("fzf-lua.path").entry_to_file(entry, o)
              items[#items + 1] = { filename = file.path, lnum = file.line or 1, col = file.col }
            end
            vim.fn.setqflist({}, "a", { items = items })
            vim.notify("Quickfix: added " .. #items .. " (" .. #vim.fn.getqflist() .. " total)", vim.log.levels.INFO)
          end,
          exec_silent = true,
        },
      }),
    }
    require("fzf-lua").setup(opts)
  end)
  return require("fzf-lua")
end

require("rogemus.lazy").command("FzfLua", M.get)

-- ─── Keymaps ──────────────────────────────────────────────────────
local function fzf_cmd(args)
  return function()
    M.get()
    vim.cmd("FzfLua " .. args)
  end
end

vim.keymap.set("n", "=", fzf_cmd("buffers"), { desc = "Open files" })
vim.keymap.set("n", "<leader>fs", function()
  M.get().live_grep({ rg_opts = search_opts().rg_opts })
end, { desc = "Grep in files (Find in Files)" })
vim.keymap.set("n", "-", function()
  M.get().files({ fd_opts = search_opts().fd_opts })
end, { desc = "Find File" })
vim.keymap.set("n", "<leader>ft", toggle_tests, { desc = "Toggle ignoring test files in fzf" })
vim.api.nvim_create_user_command("FzfToggleTests", toggle_tests, { desc = "Toggle ignoring test files in fzf" })
vim.keymap.set("n", "0", fzf_cmd("oldfiles"), { desc = "Recent Files" })
vim.keymap.set("n", "<leader>fr", fzf_cmd("oldfiles"), { desc = "Recent Files" })
vim.keymap.set("n", "<leader>gs", fzf_cmd("git_status"), { desc = "Git Status" })
vim.keymap.set("n", "<leader>/", fzf_cmd("grep_curbuf"), { desc = "Find in current file" })
vim.keymap.set("n", "<leader>m", fzf_cmd("marks"), { desc = "Marks" })
vim.keymap.set("n", "<leader>9", fzf_cmd("quickfix"), { desc = "Quickfix list" })
vim.keymap.set("n", "<leader>xx", function()
  M.get().diagnostics_workspace()
end, { desc = "Workspace diagnostics (errors)" })
vim.keymap.set("n", "<leader>xd", function()
  M.get().diagnostics_document()
end, { desc = "Document diagnostics (errors)" })
vim.keymap.set("n", "<leader>td", function()
  M.get().grep({ search = "TODO|HACK|PERF|NOTE|FIX|FIXME", no_esc = true, rg_opts = search_opts().rg_opts })
end, { desc = "List todos" })

return M
