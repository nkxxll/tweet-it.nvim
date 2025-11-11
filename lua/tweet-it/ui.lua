local M = {}

--- Configuration for UI elements
local config = {
  window = {
    width = 50,
    height = 1,
    border = 'single',
    title_pos = 'center',
    style = 'minimal',
  },
}

--- Set configuration for UI elements
--- @param opts table Configuration options
function M.set_config(opts)
  config = vim.tbl_deep_extend('force', config, opts or {})
end

--- Create a floating window with an editable buffer
--- @param title string Title for the window
--- @param callback function Callback when user submits (CR or <Leader><CR>)
--- @param height number|nil Height of the buffer (default 1)
--- @return table Table with buf and win handles
function M.create_input_buffer(title, callback, height)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_option_value('buftype', 'prompt', { buf = buf })
  vim.fn.prompt_setprompt(buf, '> ')

  local h = height or config.window.height
  local w = config.window.width
  local row = math.floor((vim.o.lines - h) / 2)
  local col = math.floor((vim.o.columns - w) / 2)

  local opts = {
    relative = 'editor',
    row = row,
    col = col,
    width = w,
    height = h,
    border = config.window.border,
    title = title,
    title_pos = config.window.title_pos,
    style = config.window.style,
  }

  local win = vim.api.nvim_open_win(buf, true, opts)
  vim.api.nvim_set_option_value('winhighlight', 'Normal:Normal,FloatBorder:Normal', { win = win })

  -- Start in insert mode
  vim.cmd('startinsert')

  local function close_buffer()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end

  local function on_submit()
    local line = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
    local prompt = vim.fn.prompt_getprompt(buf)
    local input = line:sub(#prompt + 1)
    close_buffer()
    callback(input)
  end

  -- Map Enter to submit
  vim.keymap.set('i', '<CR>', on_submit, { buffer = buf, noremap = true })

  -- Map <LocalLeader><CR> to submit (alternative)
  local leader = vim.g.maplocalleader or '\\'
  vim.keymap.set('i', leader .. '<CR>', on_submit, { buffer = buf, noremap = true })

  -- Close buffer when leaving
  vim.api.nvim_create_autocmd('BufLeave', {
    buffer = buf,
    callback = close_buffer,
    once = true,
  })

  return { buf = buf, win = win }
end

--- Create a multi-line input buffer
--- @param title string Title for the window
--- @param callback function Callback when user submits
--- @param height number Height of the buffer
--- @return table Table with buf and win handles
function M.create_multiline_buffer(title, callback, height)
  local h = height or 10
  local w = config.window.width

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_option_value('buftype', 'nofile', { buf = buf })
  vim.api.nvim_set_option_value('modifiable', true, { buf = buf })

  local row = math.floor((vim.o.lines - h) / 2)
  local col = math.floor((vim.o.columns - w) / 2)

  local opts = {
    relative = 'editor',
    row = row,
    col = col,
    width = w,
    height = h,
    border = config.window.border,
    title = title,
    title_pos = config.window.title_pos,
    style = config.window.style,
  }

  local win = vim.api.nvim_open_win(buf, true, opts)
  vim.api.nvim_set_option_value('winhighlight', 'Normal:Normal,FloatBorder:Normal', { win = win })

  -- Start in insert mode
  vim.cmd('startinsert')

  local function on_submit()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local content = table.concat(lines, '\n')
    M.close_buffer()
    callback(content)
  end

  local function close_buffer()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end

  -- Map <LocalLeader><CR> to submit
  local leader = vim.g.maplocalleader or '\\'
  vim.keymap.set('i', leader .. '<CR>', on_submit, { buffer = buf, noremap = true })
  vim.keymap.set('n', leader .. '<CR>', on_submit, { buffer = buf, noremap = true })

  -- Close buffer when leaving
  vim.api.nvim_create_autocmd('BufLeave', {
    buffer = buf,
    callback = close_buffer,
    once = true,
  })

  return { buf = buf, win = win }
end

return M
