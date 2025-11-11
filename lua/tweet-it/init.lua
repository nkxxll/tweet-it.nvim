local M = {}

local function create_input_window(title, callback, arg_height)
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_option(buf, "buftype", "prompt")
	vim.fn.prompt_setprompt(buf, "> ")
	local width = 50
	local height = arg_height or 1
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)
	local opts = {
		relative = "editor",
		row = row,
		col = col,
		width = width,
		height = height,
		border = "single",
		title = title,
		title_pos = "center",
		style = "minimal",
	}
	local win = vim.api.nvim_open_win(buf, true, opts)
	vim.api.nvim_win_set_option(win, "winhighlight", "Normal:Normal,FloatBorder:Normal")
	vim.cmd("startinsert")
	local function on_submit()
		local line = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
		local prompt = vim.fn.prompt_getprompt(buf)
		local input = line:sub(#prompt + 1)
		vim.api.nvim_win_close(win, true)
		vim.api.nvim_buf_delete(buf, { force = true })
		callback(input)
	end
	local function close_win()
		vim.api.nvim_win_close(win, true)
		vim.api.nvim_buf_delete(buf, { force = true })
	end
	vim.keymap.set("i", "<CR>", on_submit, { buffer = buf })
	vim.api.nvim_create_autocmd("BufLeave", {
		buffer = buf,
		callback = close_win,
		once = true,
	})
end

local function tweetit()
	create_input_window("Tweet Text", function(text)
		if not text or text == "" then
			return
		end
		create_input_window("Hashtags (comma separated, optional)", function(hashtags)
			local url = "https://twitter.com/intent/tweet?text=" .. vim.uri_encode(text)
			if hashtags and hashtags ~= "" then
				url = url .. "&hashtags=" .. vim.uri_encode(vim.trim(hashtags))
			end
			vim.ui.open(url)
		end)
	end)
end

local function tweetitfile(file_path)
	if not file_path or file_path == "" then
		vim.notify("Tweetitfile: no file path provided", vim.log.levels.ERROR)
		return
	end
	local ok, lines = pcall(vim.fn.readfile, file_path)
	if not ok or not lines or #lines == 0 then
		vim.notify("Tweetitfile: failed to read file " .. file_path, vim.log.levels.ERROR)
		return
	end
	local content = table.concat(lines, "\n")
	local ok2, tweets = pcall(vim.json.decode, content)
	if not ok2 or not tweets or type(tweets) ~= "table" then
		vim.notify("Tweetitfile: invalid JSON in file " .. file_path, vim.log.levels.ERROR)
		return
	end
	for _, tweet in ipairs(tweets) do
		if tweet.text and type(tweet.text) == "string" then
			local url = "https://twitter.com/intent/tweet?text=" .. vim.uri_encode(tweet.text)
			if tweet.hashtags and type(tweet.hashtags) == "table" then
				local hashtags_str = table.concat(tweet.hashtags, ",")
				url = url .. "&hashtags=" .. vim.uri_encode(hashtags_str)
			end
			vim.ui.open(url)
		end
	end
end

function M.setup()
	vim.api.nvim_create_user_command("Tweetit", tweetit, {})
	vim.api.nvim_create_user_command("Tweetitfile", function(opts)
		local file_path = opts.args
		if file_path == "" then
			file_path = vim.api.nvim_buf_get_name(0)
			if file_path == "" then
				vim.notify("Tweetitfile: no file open in current buffer", vim.log.levels.ERROR)
				return
			end
		end
		tweetitfile(file_path)
	end, { nargs = "?" })
end

M.setup()

return M
