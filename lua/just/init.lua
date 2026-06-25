local M = {}

M.config = {
  term_id = 1,
}

M.last_args = nil

-- Parse tasks and their parameters from a justfile.
-- Searches upward from cwd for justfile/Justfile if no path given.
-- Returns a list of { name = string, params = [string] }
function M.parse_justfile(path)
  if path then
    local f = io.open(path, "r")
    if not f then return {} end
    return M._parse(f)
  end
  -- search upward
  local dir = vim.fn.getcwd()
  while true do
    for _, name in ipairs({ "justfile", "Justfile", ".justfile" }) do
      local candidate = dir .. "/" .. name
      local f = io.open(candidate, "r")
      if f then return M._parse(f) end
    end
    local parent = vim.fn.fnamemodify(dir, ":h")
    if parent == dir then return {} end
    dir = parent
  end
end

function M._parse(f)
  local tasks = {}
  for line in f:lines() do
    local name, rest = line:match("^([a-zA-Z0-9_%-]+)(.-):")
    if name and not line:match("^%s*#") then
      local params = {}
      for param in rest:gmatch("[a-zA-Z_][a-zA-Z0-9_]*") do
        table.insert(params, param)
      end
      table.insert(tasks, { name = name, params = params })
    end
  end
  f:close()
  return tasks
end

-- Run just with the given argument string in a ToggleTerm terminal.
function M.run(args)
  M.last_args = args
  local Terminal = require("toggleterm.terminal").Terminal
  if M._term then
    M._term:close()
  end
  M._term = Terminal:new({
    count = M.config.term_id,
    cmd = "just " .. args,
    direction = "tab",
    use_shell = false,
    close_on_exit = false,
  })
  M._term:open()
end

return M
