local M = {}

-- Helper function to URI encode (handles both vim and non-vim environments)
local function uri_encode(str)
  if vim and vim.uri_encode then
    return vim.uri_encode(str)
  end
  -- Fallback implementation
  return str:gsub('([^%w%-_.~])', function(c)
    return string.format('%%%02X', string.byte(c))
  end)
end

-- Helper function to trim whitespace
local function trim(str)
  if vim and vim.trim then
    return vim.trim(str)
  end
  return str:match('^%s*(.-)%s*$')
end

--- Build a Twitter intent URL with various parameters
--- @param opts table Options for building the URL
---   - text: string (required) The tweet text
---   - hashtags: table|string (optional) Hashtags as table or comma-separated string
---   - url: string (optional) URL to include in tweet
---   - related: string (optional) Related accounts (comma-separated)
---   - in_reply_to_status_id: string (optional) Tweet ID to reply to
---   - reply_settings: string (optional) 'everyone', 'following', 'mentioned' (X API)
--- @return string The constructed Twitter URL
function M.build_url(opts)
  if not opts or not opts.text then
    error('twitter-url.build_url: text is required')
  end

  local url = 'https://twitter.com/intent/tweet?text=' .. uri_encode(opts.text)

  -- Handle hashtags
  if opts.hashtags then
    local hashtags_str
    if type(opts.hashtags) == 'table' then
      hashtags_str = table.concat(opts.hashtags, ',')
    else
      local split = vim.split(opts.hashtags, ',', { plain = true })
      local refined_split = {}
      for _, value in ipairs(split) do
        if value then
          table.insert(refined_split, vim.trim(value))
        end
      end
      if refined_split then
        hashtags_str = table.concat(refined_split, ',')
      else
        print('waring: table refined split was empty')
      end
    end
    if hashtags_str ~= '' then
      url = url .. '&hashtags=' .. uri_encode(trim(hashtags_str))
    end
  end

  -- Handle url parameter
  if opts.url then
    url = url .. '&url=' .. uri_encode(opts.url)
  end

  -- Handle related accounts
  if opts.related then
    url = url .. '&related=' .. uri_encode(opts.related)
  end

  -- Handle in_reply_to_status_id
  if opts.in_reply_to_status_id then
    url = url .. '&in_reply_to_status_id=' .. opts.in_reply_to_status_id
  end

  -- Note: reply_settings is not supported by Twitter intent URL API
  -- It's only available in X API v2
  if opts.reply_settings then
    -- Store for future use with X API
    -- url = url .. "&reply_settings=" .. opts.reply_settings
  end

  return url
end

--- Build a URL from a tweet object
--- @param tweet table Tweet object with text, hashtags, url, etc.
--- @return string The constructed Twitter URL
function M.build_url_from_tweet(tweet)
  if not tweet or not tweet.text or type(tweet.text) ~= 'string' then
    error('twitter-url.build_url_from_tweet: tweet.text is required and must be a string')
  end

  local opts = {
    text = tweet.text,
  }

  if tweet.hashtags then
    opts.hashtags = tweet.hashtags
  end

  if tweet.url then
    opts.url = tweet.url
  end

  if tweet.related then
    opts.related = tweet.related
  end

  if tweet.in_reply_to_status_id then
    opts.in_reply_to_status_id = tweet.in_reply_to_status_id
  end

  return M.build_url(opts)
end

return M
