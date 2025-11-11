local M = {}

local ui = require('tweet-it.ui')
local twitter_url = require('tweet-it.twitter-url')

--- Main interactive tweet command
local function tweetit()
  ui.create_multiline_buffer('Tweet Text', function(text)
    if not text or text == '' then
      return
    end
    ui.create_input_buffer('Hashtags (comma separated, optional)', function(hashtags)
      local url = twitter_url.build_url({
        text = text,
        hashtags = hashtags ~= '' and hashtags or nil,
      })
      vim.ui.open(url)
    end)
  end, 5)
end

--- Tweet from a file containing JSON with tweet objects
--- @param file_path string Path to the JSON file
local function tweetitfile(file_path)
  if not file_path or file_path == '' then
    vim.notify('Tweetitfile: no file path provided', vim.log.levels.ERROR)
    return
  end
  local ok, lines = pcall(vim.fn.readfile, file_path)
  if not ok or not lines or #lines == 0 then
    vim.notify('Tweetitfile: failed to read file ' .. file_path, vim.log.levels.ERROR)
    return
  end
  local content = table.concat(lines, '\n')
  local ok2, tweets = pcall(vim.json.decode, content)
  if not ok2 or not tweets or type(tweets) ~= 'table' then
    vim.notify('Tweetitfile: invalid JSON in file ' .. file_path, vim.log.levels.ERROR)
    return
  end
  for _, tweet in ipairs(tweets) do
    if tweet.text and type(tweet.text) == 'string' then
      local url = twitter_url.build_url_from_tweet(tweet)
      vim.ui.open(url)
    end
  end
end

--- Register all user commands
function M.setup()
  vim.api.nvim_create_user_command('Tweetit', tweetit, {})
  vim.api.nvim_create_user_command('Tweetitfile', function(opts)
    local file_path = opts.args
    if file_path == '' then
      file_path = vim.api.nvim_buf_get_name(0)
      if file_path == '' then
        vim.notify('Tweetitfile: no file open in current buffer', vim.log.levels.ERROR)
        return
      end
    end
    tweetitfile(file_path)
  end, { nargs = '?' })
end

return M
