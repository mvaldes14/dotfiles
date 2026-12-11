-- Tmux-like keymap, prefix ctrl+space

rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })

-- Splits (tmux muscle memory: v = right, h = down)
rex.bind("ctrl+space>v", "pane.split", { direction = "right" })
rex.bind("ctrl+space>ctrl+v", "pane.split", { direction = "right" })
rex.bind("ctrl+space>h", "pane.split", { direction = "down" })
rex.bind("ctrl+space>ctrl+h", "pane.split", { direction = "down" })

rex.bind("ctrl+space>w", "pane.close")
rex.bind("ctrl+space>ctrl+w", "pane.close")
rex.bind("ctrl+space>z", "pane.zoom")
rex.bind("ctrl+space>[", "pane.copy_mode.enter")
rex.bind("ctrl+space>]", "pane.paste")
rex.bind("ctrl+space>ctrl+l", "pane.send_key", { key = "ctrl+l" }) -- clear, since navigator owns ctrl+l

-- Tabs
rex.bind("ctrl+space>t", "client.tab.new")
rex.bind("ctrl+space>ctrl+t", "client.tab.new")
rex.bind("ctrl+space>l", "client.tab.previous")
rex.bind("ctrl+space>p", "client.tab.previous")
rex.bind("ctrl+space>tab", "client.tab.next")
rex.bind("ctrl+space>shift+tab", "client.tab.previous")
rex.bind("ctrl+space>,", "client.tab.rename")
for i = 1, 9 do
  rex.bind("ctrl+space>" .. i, "client.tab.goto", { index = i })
end

-- Sessions ($ is spelled shift+4)
rex.bind("ctrl+space>n", "session.new")
rex.bind("ctrl+space>shift+4", "session.rename")
rex.bind("ctrl+space>s", "pane.go_to") -- needs Settings > Developer > Experimental
rex.bind("ctrl+space>f", "sessionizer")
rex.bind("ctrl+space>o", "client.sidebar.activity.toggle") -- tmux-agent-status sidebar

rex.bind("ctrl+space>ctrl+r", "client.config.reload")

-- vim-rex-navigator: ctrl+h/j/k/l pass through to nvim; pcall in case lazy hasn't installed it
package.path = os.getenv("HOME")
  .. "/.local/share/nvim/lazy/vim-rex-navigator/rex/?.lua;"
  .. package.path

local ok, rexnav = pcall(require, "vim-rex-navigator")
if ok then
  rexnav.setup {
    focus_left = "ctrl+h",
    focus_down = "ctrl+j",
    focus_up = "ctrl+k",
    focus_right = "ctrl+l",
    move = false,
    resize = false,
    close = false,
  }
end

-- Resize: direct like tmux C-M-hjkl, or via resize mode
rex.bind("ctrl+alt+h", "pane.resize", { direction = "left", amount = 10 })
rex.bind("ctrl+alt+j", "pane.resize", { direction = "down", amount = 10 })
rex.bind("ctrl+alt+k", "pane.resize", { direction = "up", amount = 10 })
rex.bind("ctrl+alt+l", "pane.resize", { direction = "right", amount = 10 })

rex.mode("resize", { exclusive = true })
rex.bind("ctrl+space>r", "client.mode.enter", { name = "resize" })

rex.bind("resize/h", "pane.resize", { direction = "left", amount = 10 })
rex.bind("resize/j", "pane.resize", { direction = "down", amount = 10 })
rex.bind("resize/k", "pane.resize", { direction = "up", amount = 10 })
rex.bind("resize/l", "pane.resize", { direction = "right", amount = 10 })
rex.bind("resize/left", "pane.resize", { direction = "left", amount = 10 })
rex.bind("resize/down", "pane.resize", { direction = "down", amount = 10 })
rex.bind("resize/up", "pane.resize", { direction = "up", amount = 10 })
rex.bind("resize/right", "pane.resize", { direction = "right", amount = 10 })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")

-- Sessionizer: pick a dir under ~/git, switch to its session or create it
rex.action{
  name  = "sessionizer",
  title = "Sessionizer…",
  run   = function(ctx, args)
    local home = os.getenv("HOME")
    local r = rex.exec({ "find", home .. "/git", "-maxdepth", "3", "-name", ".git", "-prune", "-o", "-type", "d", "-print" })
    if not r.ok then error(r.stderr, 0) end

    local items = {}
    for dir in r.stdout:gmatch("[^\n]+") do
      items[#items + 1] = { id = dir, title = dir:match("[^/]+$"), subtitle = dir:gsub("^" .. home, "~"), icon = "folder" }
    end

    local dir = rex.ui.pick{ title = "Sessionizer", placeholder = "Filter projects", items = items }
    if dir == nil then return end

    local name = dir:match("[^/]+$"):gsub("%.", "_")
    for _, s in ipairs(rex.call("session.list").sessions or {}) do
      if s.label == name then
        return rex.client.queue("session.select", { session_id = s.session_id })
      end
    end

    local s, err = rex.call("session.create", {
      label = name,
      initial_windows = { {
        layout = { block = { flavor = "com.superlogical.terminal.shell", options = { cwd = dir } } },
      } },
    })
    if err ~= nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = s.session_id })
  end,
}
