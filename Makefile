.PHONY: test
test:
	cd lua/tweet-it && luajit twitter-url_spec.lua

.PHONY: format
format:
	stylua lua/
