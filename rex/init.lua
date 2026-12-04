-- Rex configuration, migrated from tmux (~/.tmux.conf) and Ghostty (~/.config/ghostty/config).

-- tmux: prefix ctrl+a ---------------------------------------------------------

-- ctrl+a starts every sequence below, so pressing it twice sends it to the program.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>s", "session.switch")

-- Splits
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })

-- Resize and zoom
rex.bind("ctrl+a>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>m", "pane.zoom")

-- Focus
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>o", "pane.focus_next") -- tmux `o`: cycle to the next pane

-- tmux `bind -r`: Rex has no repeat timer, so ctrl+a then ctrl+r enters a mode
-- where these keys repeat without the prefix; enter or escape leaves it.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/m", "pane.zoom")

-- Ghostty ---------------------------------------------------------------------

-- Ghostty's `keybind = performable:y=copy_to_clipboard` is not carried over: Rex has
-- no performable: counterpart, so a bare "y" binding swallowed every typed y.
