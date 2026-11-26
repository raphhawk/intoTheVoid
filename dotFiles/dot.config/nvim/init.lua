-- editor settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.shortmess:append("I")
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"
vim.opt.statusline = "  %t %h%m%r%=%-14.(%l,%c%V%) %P   "
vim.opt.tabstop = 2      -- Number of visual spaces per TAB
vim.opt.softtabstop = 2  -- Number of spaces in tab when editing
vim.opt.shiftwidth = 2   -- Number of spaces to use for autoindent
vim.opt.expandtab = true -- Convert tabs to spaces
vim.opt.guicursor = "n-v-c-i:block"
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.undofile = true
vim.opt.undolevels = 10000
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup", "fuzzy" }
vim.opt.fillchars = {
  vert = " ",
  horiz = " ",
  horizup = " ",
  horizdown = " ",
  vertleft = " ",
  vertright = " ",
  verthoriz = " ",
}

vim.keymap.set("n", "<leader>ee", function()
  vim.diagnostic.open_float(nil, {
    focusable = true,
    close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
    border = "rounded",
    source = "always", -- Shows which server reported the error (e.g., clangd, lua_ls)
    prefix = " ",
    scope = "line",    -- Shows all errors on the current line, not just under the exact character
  })
end, { silent = true, desc = "Show line diagnostics popup" })

vim.keymap.set("n", "<Esc>", function()
  vim.cmd("nohlsearch")
  -- Safely clear LSP symbol highlights if an LSP client is attached
  if #vim.lsp.get_clients({ bufnr = 0 }) > 0 then
    vim.lsp.buf.clear_references()
  end
end, { silent = true, desc = "Clear search and LSP highlights" })

-- Fix ^M (CRLF) when pasting from Windows clipboard inside MSYS2
if vim.fn.has("win32") == 1 or vim.fn.has("wsl") == 1 or vim.env.MSYSTEM ~= nil then
  vim.g.clipboard = {
    name = "msys2-windows-clipboard",
    copy = {
      ["+"] = "clip.exe",
      ["*"] = "clip.exe",
    },
    paste = {
      ["+"] =
      'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
      ["*"] =
      'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    },
    cache_enabled = 0,
  }
end

vim.opt.clipboard = "unnamedplus"

vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(ev)
    local exclude = { "gitcommit", "gitrebase" }
    if vim.tbl_contains(exclude, vim.bo[ev.buf].filetype) then
      return
    end

    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if vim.tbl_contains(exclude, vim.bo[ev.buf].filetype) then
      return
    end

    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- colorscheme settings
vim.cmd.colorscheme("falcon")
local transparent = true -- Default state on startup
local colorscheme_consistancy = true

local function set_custom_highlights()
  if colorscheme_consistancy then
    local function hl_of(group)
      return vim.api.nvim_get_hl(0, { name = group, link = false })
    end

    local normal = hl_of("Normal")
    -- If transparent is true, use "NONE"; otherwise match the theme's main background
    local bg = transparent and "NONE" or (normal.bg or "NONE")

    local c = {
      fg     = normal.fg or "#c0caf5",
      white  = "#FFFFFF",
      dim    = hl_of("Comment").fg or "#565f89",
      accent = hl_of("Function").fg or "#7aa2f7",
      orange = hl_of("Constant").fg or "#ff9e64",
      purple = hl_of("Keyword").fg or "#bb9af7",
      green  = hl_of("String").fg or "#9ece6a",
      yellow = hl_of("WarningMsg").fg or "#e0af68",
      red    = hl_of("ErrorMsg").fg or "#f7768e",
      cyan   = hl_of("Special").fg or "#7dcfff",
    }

    local groups = {
      -- Core Backgrounds
      Normal                   = { fg = c.fg, bg = bg },
      NormalNC                 = { fg = c.fg, bg = bg },
      SignColumn               = { bg = bg },
      CursorLineSign           = { bg = bg },
      EndOfBuffer              = { fg = bg, bg = bg },
      MsgArea                  = { fg = c.white, bg = bg },
      WinSeparator             = { fg = c.dim, bg = bg },

      -- StatusLine, WinBar & Line Numbers
      StatusLine               = { fg = c.orange, bg = bg, bold = true },
      StatusLineNC             = { fg = c.dim, bg = bg },
      WinBar                   = { fg = c.orange, bg = bg, bold = true },
      WinBarNC                 = { fg = c.dim, bg = bg },
      ModeMsg                  = { fg = c.orange },
      LineNr                   = { fg = c.dim, bg = bg },
      CursorLineNr             = { fg = c.orange, bg = bg, bold = true },
      MatchParen               = { fg = c.cyan, bold = true, underline = true },

      -- Floating Windows, Diagnostics & Pmenu (Matches main canvas—no grey boxes)
      NormalFloat              = { fg = c.white, bg = bg },
      FloatBorder              = { fg = c.accent, bg = bg },
      Pmenu                    = { fg = c.fg, bg = bg },
      PmenuSbar                = { bg = bg },
      DiagnosticFloatingError  = { fg = c.red, bg = bg },
      DiagnosticFloatingWarn   = { fg = c.yellow, bg = bg },
      DiagnosticFloatingInfo   = { fg = c.cyan, bg = bg },
      DiagnosticFloatingHint   = { fg = c.green, bg = bg },

      -- GitSigns & Diffs
      GitSignsAdd              = { fg = c.green, bg = bg },
      GitSignsChange           = { fg = c.yellow, bg = bg },
      GitSignsDelete           = { fg = c.red, bg = bg },
      diffAdded                = { fg = c.green },
      diffRemoved              = { fg = c.red },

      -- Neo-tree
      NeoTreeNormal            = { fg = c.fg, bg = bg },
      NeoTreeNormalNC          = { fg = c.fg, bg = bg },
      NeoTreeEndOfBuffer       = { fg = bg, bg = bg },
      NeoTreeRootName          = { fg = c.purple, bold = true },
      NeoTreeDirectoryName     = { fg = c.accent },
      NeoTreeDirectoryIcon     = { fg = c.accent },
      NeoTreeGitModified       = { fg = c.yellow },
      NeoTreeGitAdded          = { fg = c.green },
      NeoTreeGitDeleted        = { fg = c.red },
      NeoTreeGitUntracked      = { fg = c.cyan },
      NeoTreeGitUnstaged       = { fg = c.yellow },
      NeoTreeGitStaged         = { fg = c.green },

      -- Telescope
      TelescopeNormal          = { fg = c.fg, bg = bg },
      TelescopePromptNormal    = { fg = c.white, bg = bg },
      TelescopeResultsNormal   = { fg = c.fg, bg = bg },
      TelescopePreviewNormal   = { fg = c.fg, bg = bg },
      TelescopeBorder          = { fg = c.dim, bg = bg },
      TelescopePromptBorder    = { fg = c.accent, bg = bg },
      TelescopePromptPrefix    = { fg = c.orange, bg = bg },
      TelescopePromptTitle     = { fg = c.accent, bg = bg, bold = true },
      TelescopeResultsTitle    = { fg = c.purple, bg = bg, bold = true },
      TelescopePreviewTitle    = { fg = c.green, bg = bg, bold = true },
      TelescopeSelection       = { fg = c.orange, bg = bg, bold = true },
      TelescopeSelectionCaret  = { fg = c.orange, bg = bg },
      TelescopeMatching        = { fg = c.orange, bold = true },

      -- Fugitive
      fugitiveHeader           = { fg = c.accent, bold = true },
      fugitiveStagedHeading    = { fg = c.green, bold = true },
      fugitiveUnstagedHeading  = { fg = c.yellow, bold = true },
      fugitiveUntrackedHeading = { fg = c.cyan, bold = true },
      fugitiveStagedModifier   = { fg = c.green, bold = true },
      fugitiveUnstagedModifier = { fg = c.red, bold = true },
      fugitiveHash             = { fg = c.purple },
    }

    for group, opts in pairs(groups) do
      vim.api.nvim_set_hl(0, group, opts)
    end
  end
end

-- Toggle command & keymap
local function toggle_transparency()
  transparent = not transparent
  -- Re-running the active colorscheme restores its original normal.bg before applying overrides
  if vim.g.colors_name then
    vim.cmd.colorscheme(vim.g.colors_name)
  else
    set_custom_highlights()
  end
  vim.notify("Transparency: " .. (transparent and "ON" or "OFF"), vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("ToggleTransparency", toggle_transparency, {})
vim.keymap.set("n", "<leader>ut", toggle_transparency, { desc = "Toggle background transparency" })

-- Apply on startup and whenever :colorscheme changes
set_custom_highlights()

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "*",
  callback = set_custom_highlights,
})

-- PLUGINS: using the default nvim pack
-- Install all plugins
local pack_dir = vim.fn.stdpath("data") .. "/site/pack/plugins/start/"

-- Ensure the parent directory exists before cloning
vim.fn.mkdir(pack_dir, "p")

local plugins = {
  "nvim-tree/nvim-web-devicons",
  "MunifTanjim/nui.nvim",
  "nvim-lua/plenary.nvim",
  "nvim-neo-tree/neo-tree.nvim",
  "nvim-telescope/telescope.nvim",
  "nvim-treesitter/nvim-treesitter",
  "tpope/vim-fugitive",
  "lewis6991/gitsigns.nvim",
  "SmiteshP/nvim-navic",
  "ayu-theme/ayu-vim",
  "fenetikm/falcon",
}

local installed_new = false

for _, repo in ipairs(plugins) do
  local name = repo:match("([^/]+)$")
  local install_path = pack_dir .. name

  if vim.fn.isdirectory(install_path) == 0 then
    installed_new = true
    vim.notify("Installing " .. name .. "...", vim.log.levels.INFO)

    local out = vim.fn.system({
      "git",
      "clone",
      "--depth=1",
      "https://github.com/" .. repo .. ".git",
      install_path,
    })

    if vim.v.shell_error ~= 0 then
      vim.notify("Failed to clone " .. name .. ":\n" .. out, vim.log.levels.ERROR)
    else
      vim.opt.runtimepath:append(install_path)
    end
  end
end

if installed_new then
  vim.cmd("packloadall!")
  vim.cmd("silent! helptags ALL")
end

-- neo-tree setup
require("neo-tree").setup({
  close_it_last_window = true,
  enable_git_status = true,
  enable_diagnostics = true,
  window = {
    position = "current",
  },
  filesystem = {
    follow_current_file = { enable = true },
    use_libuv_file_watcher = true,
  },
  default_component_configs = {
    git_status = {
      symbols = {
        -- Change type
        added     = "+", -- or "A" if you don't use a Nerd Font
        modified  = "0", -- or "M"
        deleted   = "X", -- or "D"
        renamed   = " ", -- or "R"
        -- Status type
        untracked = "0", -- or "?"
        ignored   = "0", -- or "I"
        unstaged  = " ", -- or "U"
        staged    = "0", -- or "S"
        conflict  = "0", -- or "C"
      },
    },
  },
})

vim.keymap.set("n", "<leader>tt", ":Neotree toggle<CR>", { silent = true, desc = "Toggle Neo-tree" })

-- telescope setup
local telescope = require("telescope")
telescope.setup({})

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live Grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find Buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help Tags" })

-- nvim-navic setup
local navic = require("nvim-navic")
navic.setup({
  highlight = true,
  separator = " > ",
  depth_limit = 5,
  safe_output = true,
})

function _G.symbol_breadcrumbs()
  local location = navic.get_location()
  return location ~= "" and ("  " .. location) or ""
end

-- vim.lsp setup
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

-- Tab: Cycle completion menu -> Jump to next snippet placeholder -> Normal Tab
vim.keymap.set({ "i", "s" }, "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return "<C-n>"
  elseif vim.snippet.active({ direction = 1 }) then
    return "<cmd>lua vim.snippet.jump(1)<CR>"
  else
    return "<Tab>"
  end
end, { expr = true, silent = true, desc = "Next completion or snippet jump" })

-- Shift-Tab: Cycle completion menu backward -> Jump to previous snippet placeholder
vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return "<C-p>"
  elseif vim.snippet.active({ direction = -1 }) then
    return "<cmd>lua vim.snippet.jump(-1)<CR>"
  else
    return "<S-Tab>"
  end
end, { expr = true, silent = true, desc = "Prev completion or snippet jump" })

vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
    },
  },
})

-- C / C++
vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--query-driver=C:/msys64/ucrt64/bin/g++,C:/msys64/ucrt64/bin/clang++*",
  },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { "compile_commands.json", "CMakeLists.txt", ".clangd", ".git" },
})

-- Go
vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  settings = {
    gopls = {
      analyses = { unusedparams = true },
      staticcheck = true,
    },
  },
})

-- TypeScript & JavaScript (typescript-language-server)
vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
  },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
})

-- Rust
vim.lsp.config("rust_analyzer", {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", "rust-project.json", ".git" },
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      checkOnSave = true,
    },
  },
})

-- YAML
vim.lsp.config("yamlls", {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab" },
  root_markers = { ".git" },
})

-- JSON
vim.lsp.config("jsonls", {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
  root_markers = { "package.json", ".git" },
})

-- Docker (Dockerfile & Docker Compose)
vim.lsp.config("dockerls", {
  cmd = { "docker-langserver", "--stdio" },
  filetypes = { "dockerfile" },
  root_markers = { "Dockerfile", ".git" },
})

vim.lsp.config("docker_compose_language_service", {
  cmd = { "docker-compose-langserver", "--stdio" },
  filetypes = { "yaml.docker-compose" },
  root_markers = { "docker-compose.yaml", "docker-compose.yml", "compose.yaml", "compose.yml" },
})

-- Markdown
vim.lsp.config("marksman", {
  cmd = { "marksman", "server" },
  filetypes = { "markdown", "markdown.mdx" },
  root_markers = { ".marksman.toml", ".git" },
})

-- Make (autotools-language-server)
vim.lsp.config("autotools_ls", {
  cmd = { "autotools-language-server" },
  filetypes = { "make", "automake", "config" },
  root_markers = { "Makefile", "GNUmakefile", "configure.ac", ".git" },
})

-- CMake (cmake-language-server)
vim.lsp.config("cmake", {
  cmd = { "cmake-language-server" },
  filetypes = { "cmake" },
  root_markers = { "CMakePresets.json", "CTestConfig.cmake", "CMakeLists.txt", ".git" },
})

-- Enable all configured language servers
vim.lsp.enable({
  "lua_ls",
  "clangd",
  "gopls",
  "ts_ls",
  "rust_analyzer",
  "yamlls",
  "jsonls",
  "dockerls",
  "docker_compose_language_service",
  "marksman",
  "autotools_ls",
  "cmake",
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    -- Autoformat on save if the LSP server supports formatting
    if client and client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("LspAutoFormat_" .. ev.buf, { clear = true }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, async = false })
        end,
      })
    end

    if client and client:supports_method("textDocument/completion") then
      navic.attach(client, ev.buf)
      vim.wo.winbar = "%{%v:lua.symbol_breadcrumbs()%}"
      local chars = vim.split("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_.:->", "")
      client.server_capabilities.completionProvider.triggerCharacters = chars

      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    local opts = { buffer = ev.buf, silent = true }

    -- Navigation & Inspection
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)  -- Go to definition
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts) -- Go to declaration
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)  -- List all references
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)        -- Show hover documentation

    -- Code Actions & Refactoring
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)      -- Rename symbol
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- Quick fixes / code actions

    -- Diagnostics (Errors & Warnings)
    vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts) -- Show error message popup
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)         -- Previous error
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)         -- Next error
  end,
})
--
-- Tab: Move to next completion item (and auto-insert), or insert normal Tab
vim.keymap.set("i", "<Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, silent = true, desc = "Next completion item" })

-- Shift-Tab: Move to previous completion item (and auto-insert)
vim.keymap.set("i", "<S-Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, silent = true, desc = "Previous completion item" })

-- Enter: Confirm selection if popup is open, otherwise insert a normal newline
vim.keymap.set("i", "<CR>", function()
  return vim.fn.pumvisible() == 1 and "<C-y>" or "<CR>"
end, { expr = true, silent = true, desc = "Confirm completion" })

-- nvim-treesitter setup
require("nvim-treesitter").install({ "c", "cpp", "lua", "markdown" })
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp", "lua", "vim", "markdown" },
  callback = function()
    -- Start native Tree-sitter highlighting
    vim.treesitter.start()

    -- Optional: Enable Tree-sitter based indentation
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- gitsigns setup
-- 1. Setup Git Gutter (gitsigns.nvim)
require("gitsigns").setup({
  signs = {
    add          = { text = "│" },
    change       = { text = "│" },
    delete       = { text = "_" },
    topdelete    = { text = "‾" },
    changedelete = { text = "~" },
    untracked    = { text = "┆" },
  },
  on_attach = function(bufnr)
    local gs = package.loaded.gitsigns
    local opts = { buffer = bufnr, silent = true }

    -- Jump between git hunks (changes)
    vim.keymap.set("n", "]c", gs.next_hunk, opts)
    vim.keymap.set("n", "[c", gs.prev_hunk, opts)

    -- Preview or reset individual hunks
    vim.keymap.set("n", "<leader>gp", gs.preview_hunk, opts)
    vim.keymap.set("n", "<leader>gr", gs.reset_hunk, opts)
  end,
})

-- 2. Quick keymap for Git Fugitive status window (:Git)
vim.keymap.set("n", "<leader>gs", "<cmd>Git<CR>", { silent = true, desc = "Open Git Fugitive" })

vim.api.nvim_create_autocmd("BufWinEnter", {
  callback = function()
    if navic.is_available() then
      vim.wo.winbar = "%{%v:lua.symbol_breadcrumbs()%}"
    else
      vim.wo.winbar = "" -- Completely collapses the top winbar row
    end
  end,
})

-- Fix `:!` shell commands when using zsh on Windows / MSYS2
if vim.o.shell:match("zsh") or vim.o.shell:match("bash") then
  vim.opt.shellcmdflag = "-c"
  vim.opt.shellquote = ""
  vim.opt.shellxquote = ""
end

local snapshot_file = vim.fn.stdpath("data") .. "/plugin_snapshot.json"

-- 1. Update all plugins and save a rollback snapshot first
vim.api.nvim_create_user_command("UpdatePlugins", function()
  local pack_dir = vim.fn.stdpath("data") .. "/site/pack/plugins/start"
  local plugins = vim.fn.glob(pack_dir .. "/*", false, true)
  local snapshot = {}

  for _, plugin in ipairs(plugins) do
    if vim.fn.isdirectory(plugin .. "/.git") == 1 then
      local name = vim.fn.fnamemodify(plugin, ":t")

      -- Record current commit hash before pulling
      local current_hash = vim.trim(vim.fn.system({ "git", "-C", plugin, "rev-parse", "HEAD" }))
      snapshot[name] = current_hash

      -- Pull latest updates
      local out = vim.fn.system({ "git", "-C", plugin, "pull" })
      print(name .. ": " .. vim.trim(out))
    end
  end

  -- Save snapshot hashes to disk
  vim.fn.writefile({ vim.json.encode(snapshot) }, snapshot_file)
  vim.cmd("helptags ALL")
  print("All plugins updated! Snapshot saved for :RollbackPlugins")
end, { desc = "Update all native pack plugins and save rollback snapshot" })

-- 2. Rollback all plugins to their pre-update commit hashes
vim.api.nvim_create_user_command("RollbackPlugins", function()
  if vim.fn.filereadable(snapshot_file) == 0 then
    print("No rollback snapshot found. Run :UpdatePlugins at least once first.")
    return
  end

  local pack_dir = vim.fn.stdpath("data") .. "/site/pack/plugins/start"
  local content = table.concat(vim.fn.readfile(snapshot_file), "\n")
  local snapshot = vim.json.decode(content)

  for name, hash in pairs(snapshot) do
    local plugin = pack_dir .. "/" .. name
    if vim.fn.isdirectory(plugin .. "/.git") == 1 then
      local out = vim.fn.system({ "git", "-C", plugin, "reset", "--hard", hash })
      print(name .. ": " .. vim.trim(out))
    end
  end

  vim.cmd("helptags ALL")
  print("All plugins rolled back! Restart Neovim to reload.")
end, { desc = "Rollback native pack plugins to previous snapshot" })
