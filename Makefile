.PHONY: test check smoke snapshot shots screenshots fmt ghostty codex test-ghostty test-tmux test-ports

test: check smoke

# The theme loads cleanly, covers every group and honours its options, as
# Night and as Day.
check:
	@scripts/run.sh scripts/check.lua
	@scripts/run.sh scripts/check.lua day
	@scripts/run.sh scripts/ghostty.lua
	@scripts/run.sh scripts/codex.lua
	@scripts/run.sh scripts/check-shots.lua

# Generate the standalone theme from the same roles used by :terminal.
ghostty:
	@scripts/run.sh scripts/ghostty.lua --write

# Generate the desktop imports and terminal syntax themes for Codex.
codex:
	@scripts/run.sh scripts/codex.lua --write

test-ports: test-ghostty test-tmux

test-ghostty:
	@sh scripts/check-ghostty.sh

test-tmux:
	@sh scripts/check-tmux.sh

# lazy.nvim loads the theme the way the README says.
smoke:
	@scripts/run.sh scripts/smoke.lua
	@scripts/run.sh scripts/smoke.lua lazy

# Re-read the plugins' own highlight groups into scripts/data/plugin_groups.txt.
snapshot:
	@scripts/run.sh scripts/snapshot.lua

# Render the review screenshots into shots/. SHOTS="rust syntax" picks some;
# BACKGROUND=light renders Day, as shots/day-<name>.png.
shots:
	@ELEGY_BACKGROUND=$(BACKGROUND) scripts/run.sh scripts/shots.lua $(SHOTS)

# Refresh the Neovim screenshots in the README and offline preview.
screenshots:
	@scripts/run.sh scripts/shots.lua rust syntax editing review diff
	@ELEGY_BACKGROUND=light scripts/run.sh scripts/shots.lua rust editing review diff
	@cp shots/rust-context.png docs/screenshots/rust.png
	@cp shots/blink.png shots/lua.png shots/solidity.png docs/screenshots/
	@cp shots/day-rust-context.png docs/screenshots/day-rust.png
	@cp shots/editing.png shots/diff.png shots/quickfix.png shots/gitcommit.png docs/screenshots/
	@cp shots/day-editing.png shots/day-diff.png shots/day-quickfix.png shots/day-gitcommit.png docs/screenshots/

# Format the Lua sources (stylua.toml).
fmt:
	@$${STYLUA:-stylua} nvim scripts
