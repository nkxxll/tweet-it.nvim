local twitter_url = require('twitter-url')

-- Minimal test framework
local tests = {}
local current_suite = nil
local passed = 0
local failed = 0

local function describe(name, callback)
  local suite = {
    name = name,
    tests = {},
  }
  local parent_suite = current_suite
  current_suite = suite
  callback()
  current_suite = parent_suite
  if not parent_suite then
    table.insert(tests, suite)
  else
    table.insert(parent_suite.tests, suite)
  end
end

local function it(name, callback)
  if not current_suite then
    error('it() must be called inside describe()')
  end
  table.insert(current_suite.tests, {
    name = name,
    callback = callback,
    is_test = true,
  })
end

-- Helper assertion functions
local function assert_truthy(value, message)
  if not value then
    error(message or 'expected truthy value')
  end
end

local function assert_falsy(value, message)
  if value then
    error(message or 'expected falsy value')
  end
end

local function assert_has_error(callback)
  local ok = pcall(callback)
  if ok then
    error('expected function to throw an error')
  end
end

-- Create assert table with custom methods
if type(assert) == 'function' then
  local original_assert = assert
  assert = {
    truthy = assert_truthy,
    falsy = assert_falsy,
    has_error = assert_has_error,
    __call = original_assert,
  }
  setmetatable(assert, { __call = original_assert })
else
  assert.truthy = assert_truthy
  assert.falsy = assert_falsy
  assert.has_error = assert_has_error
end

-- Function to run all tests recursively
local function run_suite(suite, indent)
  indent = indent or 0
  local prefix = string.rep('  ', indent)

  if indent == 0 then
    print('\n' .. suite.name)
  else
    print(prefix .. suite.name)
  end

  for _, test in ipairs(suite.tests) do
    if test.is_test then
      local ok, err = pcall(test.callback)
      if ok then
        print(prefix .. '  ✓ ' .. test.name)
        passed = passed + 1
      else
        print(prefix .. '  ✗ ' .. test.name)
        print(prefix .. '    Error: ' .. tostring(err))
        failed = failed + 1
      end
    else
      run_suite(test, indent + 1)
    end
  end
end

-- Function to run all tests
local function run_tests()
  for _, suite in ipairs(tests) do
    run_suite(suite)
  end
  print('\n' .. passed .. ' passed, ' .. failed .. ' failed')
  if failed > 0 then
    os.exit(1)
  end
end

describe('twitter-url', function()
  describe('build_url', function()
    it('should build a simple URL with just text', function()
      local url = twitter_url.build_url({ text = 'Hello World' })
      assert.truthy(url:find('https://twitter.com/intent/tweet%?text='))
      assert.truthy(url:find('Hello%%20World'))
    end)

    it('should add hashtags as comma-separated string', function()
      local url = twitter_url.build_url({
        text = 'Hello',
        hashtags = 'lua,neovim',
      })
      assert.truthy(url:find('&hashtags='))
      assert.truthy(url:find('lua'))
      assert.truthy(url:find('neovim'))
    end)

    it('should add hashtags from table', function()
      local url = twitter_url.build_url({
        text = 'Hello',
        hashtags = { 'lua', 'neovim' },
      })
      assert.truthy(url:find('&hashtags='))
    end)

    it('should trim hashtags', function()
      local url = twitter_url.build_url({
        text = 'Hello',
        hashtags = '  lua  , neovim  ',
      })
      assert.truthy(url:find('&hashtags='))
    end)

    it('should add url parameter', function()
      local url = twitter_url.build_url({
        text = 'Check this out',
        url = 'https://example.com',
      })
      assert.truthy(url:find('&url='))
      assert.truthy(url:find('https'))
    end)

    it('should add related accounts', function()
      local url = twitter_url.build_url({
        text = 'Hello',
        related = 'Twitter,Neovim',
      })
      assert.truthy(url:find('&related='))
    end)

    it('should add in_reply_to_status_id', function()
      local url = twitter_url.build_url({
        text = 'Reply text',
        in_reply_to_status_id = '1234567890',
      })
      assert.truthy(url:find('&in_reply_to_status_id=1234567890'))
    end)

    it('should combine multiple parameters', function()
      local url = twitter_url.build_url({
        text = 'Hello World',
        hashtags = 'lua,neovim',
        url = 'https://example.com',
        related = 'Twitter',
      })
      assert.truthy(url:find('&hashtags='))
      assert.truthy(url:find('&url='))
      assert.truthy(url:find('&related='))
    end)

    it('should encode special characters', function()
      local url = twitter_url.build_url({
        text = 'Hello & goodbye <tag>',
      })
      assert.truthy(url:find('Hello%%20%%26%%20goodbye'))
    end)

    it('should error when text is missing', function()
      assert.has_error(function()
        twitter_url.build_url({})
      end)
    end)

    it('should handle empty hashtags string', function()
      local url = twitter_url.build_url({
        text = 'Hello',
        hashtags = '',
      })
      assert.falsy(url:find('&hashtags='))
    end)
  end)

  describe('build_url_from_tweet', function()
    it('should build URL from tweet object', function()
      local tweet = {
        text = 'Hello World',
        hashtags = { 'lua', 'neovim' },
      }
      local url = twitter_url.build_url_from_tweet(tweet)
      assert.truthy(url:find('Hello%%20World'))
      assert.truthy(url:find('&hashtags='))
    end)

    it('should handle tweet with all fields', function()
      local tweet = {
        text = 'Check this',
        hashtags = { 'lua' },
        url = 'https://example.com',
        related = 'Twitter',
        in_reply_to_status_id = '1234567890',
      }
      local url = twitter_url.build_url_from_tweet(tweet)
      assert.truthy(url:find('&hashtags='))
      assert.truthy(url:find('&url='))
      assert.truthy(url:find('&related='))
      assert.truthy(url:find('&in_reply_to_status_id='))
    end)

    it('should error when tweet.text is missing', function()
      assert.has_error(function()
        twitter_url.build_url_from_tweet({})
      end)
    end)

    it('should error when tweet.text is not a string', function()
      assert.has_error(function()
        twitter_url.build_url_from_tweet({ text = 123 })
      end)
    end)
  end)
end)

-- Run all tests
run_tests()
