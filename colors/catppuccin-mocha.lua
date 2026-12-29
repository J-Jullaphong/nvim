vim.cmd("highlight clear")

if vim.fn.exists("syntax_on") then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "catppuccin-mocha"
vim.o.termguicolors = true
vim.o.background = "dark"

local c = {
  rosewater = "#f5e0dc",
  flamingo = "#f2cdcd",
  pink = "#f5c2e7",
  mauve = "#cba6f7",
  red = "#f38ba8",
  maroon = "#eba0ac",
  peach = "#fab387",
  yellow = "#f9e2af",
  green = "#a6e3a1",
  teal = "#94e2d5",
  sky = "#89dceb",
  sapphire = "#74c7ec",
  blue = "#89b4fa",
  lavender = "#b4befe",

  text = "#cdd6f4",
  subtext1 = "#bac2de",
  subtext0 = "#a6adc8",
  overlay2 = "#9399b2",
  overlay1 = "#7f849c",
  overlay0 = "#6c7086",
  surface2 = "#585b70",
  surface1 = "#45475a",
  surface0 = "#313244",
  base = "#1e1e2e",
  mantle = "#181825",
  crust = "#11111b",
}

local set = vim.api.nvim_set_hl

local groups = {
  -- Editor
  Normal = { fg = c.text, bg = c.base },
  NormalNC = { fg = c.text, bg = c.base },
  NormalFloat = { fg = c.text, bg = c.mantle },
  FloatBorder = { fg = c.surface2, bg = c.mantle },
  FloatTitle = { fg = c.blue, bg = c.mantle, bold = true },

  EndOfBuffer = { fg = c.base },
  SignColumn = { bg = c.base },
  Folded = { fg = c.overlay1, bg = c.mantle },
  FoldColumn = { fg = c.overlay1, bg = c.base },

  LineNr = { fg = c.surface2 },
  CursorLine = { bg = c.surface0 },
  CursorLineNr = { fg = c.lavender, bold = true },
  CursorColumn = { bg = c.surface0 },
  ColorColumn = { bg = c.surface0 },

  Cursor = { fg = c.base, bg = c.rosewater },
  lCursor = { fg = c.base, bg = c.rosewater },
  TermCursor = { fg = c.base, bg = c.rosewater },

  Visual = { bg = c.surface2 },
  VisualNOS = { bg = c.surface1 },
  Search = { fg = c.base, bg = c.green },
  IncSearch = { fg = c.base, bg = c.peach },
  CurSearch = { fg = c.base, bg = c.peach, bold = true },
  Substitute = { fg = c.base, bg = c.peach },

  MatchParen = { fg = c.peach, bold = true, underline = true },
  NonText = { fg = c.surface1 },
  Whitespace = { fg = c.surface1 },
  SpecialKey = { fg = c.surface1 },
  Conceal = { fg = c.overlay1 },

  WinSeparator = { fg = c.surface0 },
  VertSplit = { fg = c.surface0 },
  StatusLine = { fg = c.text, bg = c.mantle },
  StatusLineNC = { fg = c.overlay1, bg = c.crust },
  TabLine = { fg = c.subtext0, bg = c.mantle },
  TabLineFill = { bg = c.crust },
  TabLineSel = { fg = c.text, bg = c.surface0, bold = true },

  Directory = { fg = c.blue, bold = true },

  -- Syntax
  Comment = { fg = c.overlay2, italic = true },
  Constant = { fg = c.peach },
  String = { fg = c.green },
  Character = { fg = c.green },
  Number = { fg = c.peach },
  Boolean = { fg = c.peach },
  Float = { fg = c.peach },

  Identifier = { fg = c.text },
  Function = { fg = c.blue },

  Statement = { fg = c.mauve },
  Conditional = { fg = c.mauve },
  Repeat = { fg = c.mauve },
  Label = { fg = c.sapphire },
  Operator = { fg = c.sky },
  Keyword = { fg = c.mauve },
  Exception = { fg = c.mauve },

  PreProc = { fg = c.pink },
  Include = { fg = c.pink },
  Define = { fg = c.mauve },
  Macro = { fg = c.mauve },
  PreCondit = { fg = c.pink },

  Type = { fg = c.yellow },
  StorageClass = { fg = c.mauve },
  Structure = { fg = c.yellow },
  Typedef = { fg = c.yellow },

  Special = { fg = c.pink },
  SpecialChar = { fg = c.pink },
  Tag = { fg = c.mauve },
  Delimiter = { fg = c.overlay2 },
  SpecialComment = { fg = c.teal, italic = true },
  Debug = { fg = c.red },

  Underlined = { underline = true },
  Bold = { bold = true },
  Italic = { italic = true },
  Error = { fg = c.red },
  Todo = { fg = c.base, bg = c.yellow, bold = true },

  -- Popup menu
  Pmenu = { fg = c.text, bg = c.surface0 },
  PmenuSel = { fg = c.base, bg = c.blue, bold = true },
  PmenuSbar = { bg = c.surface1 },
  PmenuThumb = { bg = c.overlay0 },

  -- Statusline modes
  StlNormal  = { fg = c.base, bg = c.blue, bold = true },
  StlInsert  = { fg = c.base, bg = c.green, bold = true },
  StlVisual  = { fg = c.base, bg = c.mauve, bold = true },
  StlReplace = { fg = c.base, bg = c.red, bold = true },
  StlCommand = { fg = c.base, bg = c.yellow, bold = true },
  StlTerminal = { fg = c.base, bg = c.teal, bold = true },
  StlGit     = { fg = c.subtext0, bg = c.surface0, bold = true },

  -- Messages
  ErrorMsg = { fg = c.red },
  WarningMsg = { fg = c.yellow },
  ModeMsg = { fg = c.text },
  MoreMsg = { fg = c.teal },
  Question = { fg = c.blue },

  -- Diagnostics
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.yellow },
  DiagnosticInfo = { fg = c.sky },
  DiagnosticHint = { fg = c.teal },
  DiagnosticOk = { fg = c.green },

  DiagnosticUnderlineError = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.yellow },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.sky },
  DiagnosticUnderlineHint = { undercurl = true, sp = c.teal },

  -- Diff
  DiffAdd = { fg = c.green, bg = "#28352f" },
  DiffChange = { fg = c.yellow, bg = "#36352f" },
  DiffDelete = { fg = c.red, bg = "#3b2934" },
  DiffText = { fg = c.blue, bg = "#3b3e52", bold = true },

  -- Spell
  SpellBad = { undercurl = true, sp = c.red },
  SpellCap = { undercurl = true, sp = c.yellow },
  SpellLocal = { undercurl = true, sp = c.blue },
  SpellRare = { undercurl = true, sp = c.pink },

  -- Tree-sitter
  ["@variable"] = { fg = c.text },
  ["@variable.builtin"] = { fg = c.red },
  ["@variable.parameter"] = { fg = c.maroon },
  ["@variable.member"] = { fg = c.blue },

  ["@constant"] = { fg = c.peach },
  ["@constant.builtin"] = { fg = c.peach },
  ["@module"] = { fg = c.yellow },

  ["@string"] = { fg = c.green },
  ["@string.escape"] = { fg = c.pink },
  ["@string.special"] = { fg = c.pink },
  ["@character"] = { fg = c.green },

  ["@number"] = { fg = c.peach },
  ["@boolean"] = { fg = c.peach },
  ["@float"] = { fg = c.peach },

  ["@function"] = { fg = c.blue },
  ["@function.call"] = { fg = c.blue },
  ["@function.builtin"] = { fg = c.blue },
  ["@function.method"] = { fg = c.blue },
  ["@method"] = { fg = c.blue },
  ["@constructor"] = { fg = c.sapphire },

  ["@keyword"] = { fg = c.mauve },
  ["@keyword.function"] = { fg = c.mauve },
  ["@keyword.return"] = { fg = c.mauve },
  ["@keyword.operator"] = { fg = c.mauve },
  ["@conditional"] = { fg = c.mauve },
  ["@repeat"] = { fg = c.mauve },
  ["@exception"] = { fg = c.mauve },

  ["@operator"] = { fg = c.sky },
  ["@type"] = { fg = c.yellow },
  ["@type.builtin"] = { fg = c.yellow },
  ["@attribute"] = { fg = c.yellow },
  ["@property"] = { fg = c.blue },
  ["@field"] = { fg = c.blue },

  ["@comment"] = { fg = c.overlay2, italic = true },
  ["@punctuation.bracket"] = { fg = c.overlay2 },
  ["@punctuation.delimiter"] = { fg = c.overlay2 },
  ["@punctuation.special"] = { fg = c.sky },

  ["@tag"] = { fg = c.mauve },
  ["@tag.attribute"] = { fg = c.yellow },
  ["@tag.delimiter"] = { fg = c.overlay2 },

  -- LSP semantic tokens
  ["@lsp.type.class"] = { fg = c.yellow },
  ["@lsp.type.interface"] = { fg = c.yellow },
  ["@lsp.type.enum"] = { fg = c.yellow },
  ["@lsp.type.function"] = { fg = c.blue },
  ["@lsp.type.method"] = { fg = c.blue },
  ["@lsp.type.variable"] = { fg = c.text },
  ["@lsp.type.parameter"] = { fg = c.maroon },
  ["@lsp.type.property"] = { fg = c.blue },
  ["@lsp.type.keyword"] = { fg = c.mauve },
  ["@lsp.type.namespace"] = { fg = c.yellow },
  ["@lsp.type.type"] = { fg = c.yellow },
  ["@lsp.type.enumMember"] = { fg = c.teal },

  -- LSP references
  LspReferenceText = { bg = c.surface1 },
  LspReferenceRead = { bg = c.surface1 },
  LspReferenceWrite = { bg = c.surface2 },

  -- Git signs (generic)
  GitSignsAdd = { fg = c.green },
  GitSignsChange = { fg = c.yellow },
  GitSignsDelete = { fg = c.red },
}

for group, opts in pairs(groups) do
  set(0, group, opts)
end

-- Terminal colors
vim.g.terminal_color_0 = c.surface1
vim.g.terminal_color_1 = c.red
vim.g.terminal_color_2 = c.green
vim.g.terminal_color_3 = c.yellow
vim.g.terminal_color_4 = c.blue
vim.g.terminal_color_5 = c.pink
vim.g.terminal_color_6 = c.teal
vim.g.terminal_color_7 = c.subtext1
vim.g.terminal_color_8 = c.surface2
vim.g.terminal_color_9 = c.red
vim.g.terminal_color_10 = c.green
vim.g.terminal_color_11 = c.yellow
vim.g.terminal_color_12 = c.blue
vim.g.terminal_color_13 = c.pink
vim.g.terminal_color_14 = c.teal
vim.g.terminal_color_15 = c.text

