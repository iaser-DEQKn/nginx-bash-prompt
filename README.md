# nginx-bash-prompt

A two-line Bash prompt that shows the current time on the first line and the working directory on the second. Layout, colors, and directory shortening are read from `config/prompt.toml`.

Add this line to `~/.bashrc`:

```bash
source "$HOME/nginx-bash-prompt/prompt.sh"
```

Preview the prompt without changing the current shell:

```bash
./prompt.sh --demo
```

Run the checks with:

```bash
bash tests/test_prompt.sh
```
