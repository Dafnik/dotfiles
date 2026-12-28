# Dotfiles

## Setup

Create the folders that hold other local files first. Otherwise stow links the
whole folder into this repo, including Codex and Claude credentials.

```sh
mkdir -p ~/.claude/skills ~/.codex ~/.config
cd ~/dotfiles && stow .
```

Claude and Codex share `.agents/AGENTS.md`. `.claude/CLAUDE.md` and
`.codex/AGENTS.md` link to it.

## Neovim

Install the Neovim package with GNU Stow. It uses Neovim 0.12 or newer, Git,
and `fzf` on `PATH`. The first launch installs plugins from `nvim-pack-lock.json`.

```sh
stow -d ~/dotfiles/stow -t ~ nvim
```

The config mirrors `.ideavimrc`. Ctrl-N and Ctrl-P cycle file buffers, which
appear in the tabline. Alt shortcuts depend on the terminal sending Alt as Meta.
Code navigation and refactoring use the active language server. The config
looks for `ngserver`, `kotlin-lsp`, and `lua-language-server` on `PATH`.
For TypeScript it uses `tsc` 7 or newer or `tsgo` when available, with
`typescript-language-server` as a fallback for older TypeScript versions.

Space `gt` searches for a related test file by name. Space `wm` exchanges splits.
Space `df` toggles Neovide fullscreen or tmux pane zoom. In other terminals, use
the terminal's fullscreen shortcut.

## Skills

`skills-lock.json` in this directory tracks all externally installed skills.
Update them from the dotfiles root:

```sh
cd ~/dotfiles
vpx skills update --project
```

Add skills from the same directory without `--global`:

```sh
vpx skills add <owner/repo> --skill <skill-name>
```

Skills live in `.agents/skills`. The existing `~/.agents` symlink points to
`~/dotfiles/.agents`, so these skills are also available globally.
Locally authored skills such as `github-gitlab-attribution` stay in that directory
without an upstream lock entry.

The CLI uses different lock formats for project and global installs. Its global
state file, `.agents/.skill-lock.json`, is ignored if the CLI recreates it for
preferences. Use the project commands above to keep skill tracking in the root
lock file.
