# Refactoring plan

The current project implemented in `lua/tweet-it/init.lua` should be refactored.

## components of the refactoring step

- make a twitter url component called `/lua/tweet-it/twitter-url.lua`
  - it should be able to use the features of the post url like:
  - hashtags
  - urls with the `url` parameter
  - referals
  - etc. documentation found here:
    https://developer.x.com/en/docs/x-for-websites/tweet-button/overview?utm_source=chatgpt.com
- add testing for the new `twitter-url.lua` component
  - the url creation for different parameters of the url builder api should be
    tested with some expected values
- refactor out the ui logic to `lua/tweet-it/ui.lua` the input field should be a
  normal nvim buffer with all the normal keymaps except that "<local leader>
  <enter>" should submit the post and if you leave the buffer the buffer should
  be closed and deleted
  - the tweet buffer should have multiple rows
  - the hashtag buffer can be one row
- the autocommands for the user commands should be refactored out into a
  `autocommands.lua` component and included int he init.lua file
