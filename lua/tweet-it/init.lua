local M = {}

local autocommands = require('tweet-it.autocommands')

--- Setup the plugin
function M.setup(opts)
  opts = opts or {}

  -- Setup UI configuration if provided
  if opts.ui then
    local ui = require('tweet-it.ui')
    ui.set_config(opts.ui)
  end

  -- Register commands
  autocommands.setup()
end

return M
