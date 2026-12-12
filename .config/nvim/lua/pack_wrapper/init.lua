local M = {}

local augroup = vim.api.nvim_create_augroup("PackLazy", { clear = true })

---@alias pack.spec string|vim.pack.Spec

---@class pack.keymap
---@field [1] string|string[]
---@field [2] string
---@field [3] string|function
---@field [4]? vim.keymap.set.Opts

---@class pack.plugin
---@field [1] pack.spec[]
---@field events? vim.api.keyset.events[]
---@field filetypes? string[]
---@field commands? string[]
---@field keymaps? pack.keymap[]
---@field init? fun()
---@field setup? fun()

-- Add plugin specs and run setup after they are available. vim.pack resolves pkg.json dependencies.
---@param specs pack.spec[]
---@param setup? fun()
local function load(specs, setup)
  vim.pack.add(specs)

  if setup then
    setup()
  end
end

-- Load the plugin once when any of the given events fire.
---@param events vim.api.keyset.events[]
---@param fn fun()
local function on_events(events, fn)
  vim.api.nvim_create_autocmd(events, {
    group = augroup,
    once = true,
    callback = fn,
  })
end

-- Load the plugin once on first match of any of the given filetypes.
---@param filetypes string[]
---@param fn fun()
local function on_filetypes(filetypes, fn)
  vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = filetypes,
    once = true,
    callback = fn,
  })
end

-- Create user commands that load the plugin on first invocation, then re-run the original command.
---@param commands string[]
---@param fn fun()
local function on_commands(commands, fn)
  for _, cmd in ipairs(commands) do
    local command = cmd

    vim.api.nvim_create_user_command(command, function(args)
      for _, name in ipairs(commands) do
        vim.api.nvim_del_user_command(name)
      end

      fn()

      vim.api.nvim_cmd({
        cmd = command,
        -- Fugitive's :G/:Git commands accept one optional argument containing the full Git command.
        args = args.args ~= "" and { args.args } or {},
        bang = args.bang,
        mods = args.smods,
      }, {})
    end, { nargs = "*", bang = true })
  end
end

-- Set a single keymap, handling both function- and command-string RHS.
---@param km pack.keymap
local function set_keymap(km)
  local mode, lhs, rhs, opts = km[1], km[2], km[3], km[4] or {}

  vim.keymap.set(mode, lhs, type(rhs) == "function" and rhs or ":" .. rhs .. "<CR>", opts)
end

-- Create lazy-loading keymaps. The first invocation loads the plugin and replaces all keymaps with their direct mappings.
---@param keymaps pack.keymap[]
---@param fn fun()
local function on_keymaps(keymaps, fn)
  for _, km in ipairs(keymaps) do
    local mode, lhs, rhs, opts = km[1], km[2], km[3], km[4] or {}

    vim.keymap.set(mode, lhs, function()
      fn()

      for _, k in ipairs(keymaps) do
        set_keymap(k)
      end

      if type(rhs) == "function" then
        rhs()
      else
        vim.cmd(rhs)
      end
    end, opts)
  end
end

-- Register a plugin with lazy-loading triggers (events, filetypes, commands, keymaps).
---@param plugin pack.plugin
local function register(plugin)
  local done = false
  -- runs immediately during startup
  if plugin.init then
    plugin.init()
  end

  local function lazy()
    if done then
      return
    end

    done = true
    load(plugin[1], plugin.setup)
  end

  if plugin.events then
    on_events(plugin.events, lazy)
  end

  if plugin.filetypes then
    on_filetypes(plugin.filetypes, lazy)
  end

  if plugin.commands then
    on_commands(plugin.commands, lazy)
  end

  if plugin.keymaps then
    on_keymaps(plugin.keymaps, lazy)
  end

  if not (plugin.events or plugin.filetypes or plugin.commands or plugin.keymaps) then
    lazy()
  end
end

-- Register multiple plugins with their lazy-loading configuration.
-- Usage:
--   pack.load({
--     { "https://github.com/user/repo" },
--     commands = { "Cmd" },
--     keymaps = { { "n", "<leader>x", "Cmd", { desc = "..." } } },
--     setup = function() require("repo").setup({}) end,
--   })
---@param ... pack.plugin
function M.load(...)
  for _, plugin in ipairs({ ... }) do
    register(plugin)
  end
end

return M
