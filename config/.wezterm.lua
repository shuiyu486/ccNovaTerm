local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Placeholder is replaced by the installer with an absolute Nushell path.
config.default_prog = { '__NU_PATH__' }
config.font = wezterm.font 'JetBrainsMono Nerd Font Mono'
config.font_size = 11
config.color_scheme = 'Catppuccin Mocha'
-- 软件渲染（可选，仅 Windows）：部分 NVIDIA 驱动在关屏/唤醒时会在 d3d11.dll 里崩溃，连带关掉整个 WezTerm。
-- 用法：把 WezTerm 安装目录下的 mesa\opengl32.dll 复制一份到安装目录根；检测到这份文件才启用 Software。
-- 不要改成无条件设置：没有这份文件时 Software 实际仍走独显，macOS 也不需要。
-- 升级或重装 WezTerm 后检查这份文件，必要时重新复制。
if wezterm.target_triple:find('windows', 1, true) and wezterm.executable_dir then
  local mesa = io.open(wezterm.executable_dir .. '/opengl32.dll', 'rb')
  if mesa then
    mesa:close()
    config.front_end = 'Software'
  end
end
config.window_padding = { left = 8, right = 8, top = 4, bottom = 4 }
config.initial_cols = 120
config.initial_rows = 32
config.enable_scroll_bar = true
config.window_decorations = 'RESIZE'
-- Kitty keyboard protocol disabled: interferes with Claude Code and other TUI apps
-- that don't decode Kitty CSI sequences (causes dropped characters like , [ and IME truncation)
config.enable_kitty_keyboard = false

config.default_cursor_style = 'BlinkingBar'
config.cursor_blink_rate = 500

config.keys = {
  { key = 'v', mods = 'ALT', action = wezterm.action.PasteFrom 'Clipboard' },
  { key = 'c', mods = 'ALT', action = wezterm.action.CopyTo 'Clipboard' },
  { key = 't', mods = 'CTRL|SHIFT', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
  { key = 'w', mods = 'CTRL|SHIFT', action = wezterm.action.CloseCurrentTab { confirm = true } },
  { key = 'd', mods = 'ALT', action = wezterm.action.SplitPane { direction = 'Right', size = { Percent = 50 } } },
  { key = 'd', mods = 'ALT|SHIFT', action = wezterm.action.SplitPane { direction = 'Down', size = { Percent = 50 } } },
  { key = 'LeftArrow', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Right' },
  { key = 'UpArrow', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Up' },
  { key = 'DownArrow', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Down' },
  { key = 'x', mods = 'ALT', action = wezterm.action.CloseCurrentPane { confirm = true } },
  { key = 'h', mods = 'ALT', action = wezterm.action.Hide },
  { key = 'Enter', mods = 'SHIFT', action = wezterm.action.SendString '\x1b[13;2u' },
  -- Claude Code: Ctrl+Q sends 20×Ctrl+U (handles multi-line), Ctrl+Z sends Ctrl+Y (yank restore)
  { key = 'q', mods = 'CTRL', action = wezterm.action.SendString '\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15\x15' },
  { key = 'z', mods = 'CTRL', action = wezterm.action.SendKey { key = 'y', mods = 'CTRL' } },
  -- Alt+数字键 切换标签页（0-indexed：Alt+1=第1个标签）
  { key = '1', mods = 'ALT', action = wezterm.action.ActivateTab(0) },
  { key = '2', mods = 'ALT', action = wezterm.action.ActivateTab(1) },
  { key = '3', mods = 'ALT', action = wezterm.action.ActivateTab(2) },
  { key = '4', mods = 'ALT', action = wezterm.action.ActivateTab(3) },
  { key = '5', mods = 'ALT', action = wezterm.action.ActivateTab(4) },
  { key = '6', mods = 'ALT', action = wezterm.action.ActivateTab(5) },
  { key = '7', mods = 'ALT', action = wezterm.action.ActivateTab(6) },
  { key = '8', mods = 'ALT', action = wezterm.action.ActivateTab(7) },
  { key = '9', mods = 'ALT', action = wezterm.action.ActivateTab(8) },
}

config.hyperlink_rules = wezterm.default_hyperlink_rules()
table.insert(config.hyperlink_rules, { regex = [[\b([A-Za-z]:[^\s<>(){}'"|&;]+)\b]], format = 'file:///$1' })
table.insert(config.hyperlink_rules, { regex = [[\b(/(?:[a-zA-Z0-9._-]+/)+[a-zA-Z0-9._-]+)\b]], format = 'file://$1' })

config.mouse_bindings = {
  { event = { Up = { streak = 1, button = 'Left' } }, mods = 'NONE', action = wezterm.action.CompleteSelectionOrOpenLinkAtMouseCursor 'Clipboard' },
  { event = { Up = { streak = 2, button = 'Left' } }, mods = 'NONE', action = wezterm.action.CompleteSelectionOrOpenLinkAtMouseCursor 'Clipboard' },
  { event = { Up = { streak = 3, button = 'Left' } }, mods = 'NONE', action = wezterm.action.CompleteSelectionOrOpenLinkAtMouseCursor 'Clipboard' },
  { event = { Down = { streak = 1, button = 'Right' } }, mods = 'NONE', action = wezterm.action_callback(function(window, pane)
    if window:get_selection_text_for_pane(pane) ~= '' then
      window:perform_action(wezterm.action.CopyTo 'Clipboard', pane)
      window:perform_action(wezterm.action.ClearSelection, pane)
    else
      window:perform_action(wezterm.action.PasteFrom 'Clipboard', pane)
    end
  end) },
}

return config
