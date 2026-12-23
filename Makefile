# Entry points for this machine's dotfiles. rcup's hooks/post-up converges mise.
SKILL := ./scripts/skill

.PHONY: up install check wallpaper

# Sync an installed machine: pull, relink, check the skill store.
up:
	git pull
	rcup -v
	$(SKILL) prune
	$(SKILL) lint

# Bootstrap a fresh clone; Homebrew must already be installed.
install:
	brew bundle
	rcup -v
	$(SKILL) lint

# Syntax-check scripts/ by shebang: shell (+shellcheck, not zsh), ruby, python.
check:
	@command -v shellcheck >/dev/null || { echo "Error: shellcheck not installed (brew install shellcheck)."; exit 1; }
	@n=0; rc=0; for f in scripts/*; do \
		[ -f "$$f" ] && [ ! -L "$$f" ] || continue; \
		case "$$(head -n1 "$$f")" in \
			*bash*|*/sh|*"env sh"*) bash -n "$$f" && shellcheck "$$f" || rc=1;; \
			*zsh*) zsh -n "$$f" || rc=1;; \
			*ruby*) ruby -c "$$f" >/dev/null || rc=1;; \
			*python*) python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read(), sys.argv[1])' "$$f" || rc=1;; \
			*) continue;; \
		esac; n=$$((n+1)); \
	done; echo "checked $$n scripts"; exit $$rc

# Render the pixel-exact wallpapers for the live displays and set them.
wallpaper:
	./scripts/wallpaper --apply
