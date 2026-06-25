local just = require("just")
local complete = require("just.complete")

just.setup = function(opts)
  just.config = vim.tbl_deep_extend("force", just.config, opts or {})
end

vim.api.nvim_create_user_command("J", function(opts)
  local args = opts.args ~= "" and opts.args or just.last_args
  if not args then
    vim.notify("just.nvim: no task specified", vim.log.levels.WARN)
    return
  end
  just.run(args)
end, {
  nargs = "*",
  complete = function(arg_lead, cmdline, cursorpos)
    return complete.complete(arg_lead, cmdline, cursorpos)
  end,
  desc = "Run just task(s) in a ToggleTerm terminal",
})

local hint_buf = nil
local hint_win = nil

local function close_hint()
  if hint_win and vim.api.nvim_win_is_valid(hint_win) then
    vim.api.nvim_win_close(hint_win, true)
  end
  hint_win = nil
end

local function show_hint(text)
  if not hint_buf or not vim.api.nvim_buf_is_valid(hint_buf) then
    hint_buf = vim.api.nvim_create_buf(false, true)
  end
  vim.api.nvim_buf_set_lines(hint_buf, 0, -1, false, { " " .. text .. " " })
  local width = #text + 2
  local col = math.max(0, vim.fn.getcmdpos() - 1)
  -- clamp so the window doesn't go off-screen
  col = math.min(col, vim.o.columns - width - 1)
  local cfg = {
    relative = "editor",
    row = vim.o.lines - 2,
    col = col,
    width = width,
    height = 1,
    style = "minimal",
    border = "none",
    focusable = false,
    zindex = 250,
  }
  if hint_win and vim.api.nvim_win_is_valid(hint_win) then
    vim.api.nvim_win_set_config(hint_win, cfg)
  else
    local ok, win = pcall(vim.api.nvim_open_win, hint_buf, false, cfg)
    if ok then
      hint_win = win
      vim.api.nvim_set_option_value("winhl", "Normal:Comment", { win = hint_win })
    end
  end
  vim.cmd("redraw!")
end

vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = ":",
  callback = function()
    local cmdline = vim.fn.getcmdline()
    local after_cmd = cmdline:match("^%s*J%s+(.*)")
    if not after_cmd then close_hint(); return end
    local hint = complete.param_hint(after_cmd, just.parse_justfile())
    if hint then show_hint(hint) else close_hint() end
  end,
})

vim.api.nvim_create_autocmd("CmdlineLeave", {
  pattern = ":",
  callback = close_hint,
})
