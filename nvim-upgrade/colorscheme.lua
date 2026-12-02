return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        vim.cmd("highlight clear")
        if vim.fn.exists("syntax_on") then
          vim.cmd("syntax reset")
        end

        vim.o.termguicolors = true
        vim.o.background = "dark"
        vim.g.colors_name = "fuzzel_mono"

        local c = {
          bg        = "NONE",    -- Transparent background (uses terminal bg)
          surface   = "#292a2d", -- Solid dark backing for popups/autocomplete
          selection = "#3c4043", -- Fuzzel selection bar
          border    = "#9aa0a6", -- Fuzzel border & comments
          fg        = "#f1f3f4", -- Fuzzel main text
          bright    = "#ffffff", -- Fuzzel active/match text
          muted     = "#5f6368", -- Line numbers & dividers
          silver    = "#bdc1c6", -- Strings
        }

        local hl = function(group, opts)
          vim.api.nvim_set_hl(0, group, opts)
        end

        -- Core UI (Transparent)
        hl("Normal", { fg = c.fg, bg = c.bg })
        hl("NormalNC", { fg = c.fg, bg = c.bg })
        hl("SignColumn", { fg = c.muted, bg = c.bg })
        hl("EndOfBuffer", { fg = c.muted, bg = c.bg })
        hl("NormalFloat", { fg = c.fg, bg = c.bg })
        hl("FloatBorder", { fg = c.border, bg = c.bg })
        hl("CursorLine", { bg = c.selection })
        hl("CursorLineNr", { fg = c.bright, bold = true })
        hl("LineNr", { fg = c.muted, bg = c.bg })
        hl("Visual", { bg = c.selection })
        hl("Search", { fg = c.bright, bg = c.selection, bold = true })
        hl("IncSearch", { fg = "#202124", bg = c.bright, bold = true })
        hl("StatusLine", { fg = c.fg, bg = c.selection })
        hl("StatusLineNC", { fg = c.border, bg = c.bg })
        hl("WinSeparator", { fg = c.muted, bg = c.bg })

        -- Autocomplete Menu (Kept solid dark so text stays readable)
        hl("Pmenu", { fg = c.fg, bg = c.surface })
        hl("PmenuSel", { fg = c.bright, bg = c.selection, bold = true })
        hl("PmenuSbar", { bg = c.surface })
        hl("PmenuThumb", { bg = c.border })

        -- Monochrome Syntax & Treesitter
        hl("Comment", { fg = c.border, italic = true })
        hl("Constant", { fg = c.bright })
        hl("String", { fg = c.silver })
        hl("Identifier", { fg = c.fg })
        hl("Function", { fg = c.bright, bold = true })
        hl("Statement", { fg = c.fg, bold = true })
        hl("Keyword", { fg = c.bright, bold = true })
        hl("Type", { fg = "#dadce0", bold = true })
        hl("Special", { fg = c.bright })
        hl("Operator", { fg = c.border })
        hl("Delimiter", { fg = c.border })

        -- Telescope / Snacks Picker (Transparent like Fuzzel)
        hl("TelescopeNormal", { fg = c.fg, bg = c.bg })
        hl("TelescopeBorder", { fg = c.border, bg = c.bg })
        hl("TelescopePromptNormal", { fg = c.bright, bg = c.bg })
        hl("TelescopePromptBorder", { fg = c.border, bg = c.bg })
        hl("TelescopeSelection", { fg = c.bright, bg = c.selection, bold = true })
        hl("TelescopeMatching", { fg = c.bright, bold = true, underline = true })

        -- Neo-tree / File Explorer (Transparent)
        hl("NeoTreeNormal", { fg = c.fg, bg = c.bg })
        hl("NeoTreeNormalNC", { fg = c.fg, bg = c.bg })
        hl("NeoTreeEndOfBuffer", { fg = c.muted, bg = c.bg })
        hl("NeoTreeCursorLine", { fg = c.bright, bg = c.selection, bold = true })
        hl("NeoTreeWinSeparator", { fg = c.muted, bg = c.bg })
      end,
    },
  },
}
