# Tweet It Nvim

...is a NeoVim plugin to either manage or instantly tweet something from within
NeoVim. How doesn't know the feeling you are making notes about your most liked
blog and you see a quote something that catches your eyes and you want to tweet
it but do you really want to go to Twitter formally known as X and post
something? No! You are a maker you want to have a TUI that lets you write the
post and then only then sends you to the Twitter side but only to hit the post
button (and also because oauth is a plague and the good old Twitters and Googles
do not really want you to use it).

## Screenshots

![example json file](./screenshots/json-file.png)
![example dialog](./screenshots/dialog.png)

## Installation

### Using lazy.nvim

Add the following to your lazy.nvim configuration:

```lua
{
  "nkxxll/tweet-it.nvim",
  config = function()
    require("tweet-it").setup({
      -- optional configuration here
    })
  end,
}
```

Or with minimal setup:

```lua
{
  "nkxxll/tweet-it.nvim",
  lazy = false,
  opts = {}
}
```

You have to call setup to load the plugin...

### Keymaps

```lua
{
	"nkxxll/tweet-it.nvim",
	lazy = true,
	config = function()
		local ti = require("tweet-it")
		ti.setup()
	end,
	keys = {
	  { "<leader>tt", "<cmd>Tweetit<cr>", desc = "Write a tweet" },
	  { "<leader>tF", "<cmd>Tweetitfile<cr>", desc = "Write a tweet from a file" },
	}
}
```

## Ways to post

- `:Tweetit` opens a dialog that lets you fill in the necessary fields for a
  tweet.
- `:Tweetitfile` different file formats can be used to specify the format of a
  tweet like JSON, TOML, YAML, TXT, Markdown

- `:Tweetitfile` also works with a selection of a text in any format

Examples:

```json
[
  {
    "text": "this is some text",
    "hashtags": ["this", "is", "cool"]
  },
  {
    "text": "second"
  }
]
```

```toml
[[tweets]]
text = "this is some text"
hashtags = ["this", "is", "cool"]

[[tweets]]
text = "second"
```

```yaml
- first_tweet:
  text: "this is some text"
  hashtags: ["this", "is", "cool"]
- second_tweet:
  text: "second"
```

```
<name>
text: this is some text
hashtags: "this is" cool cool

<name2>
text: second
```

```md
# tweet one
## text
this is some text
## hashtags
# tweet two
## text
second
```

## Contributions

Most of the code in this plugin was written with AI assistance. If you spot any stylistic or functional issues, you're very welcome to fix them and submit a PR. This is a great project for anyone looking to make their first contribution to a NeoVim plugin.
