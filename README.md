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
