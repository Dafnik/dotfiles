# Shell commands

- The shell is zsh. Quote wildcards that are meant for the program, not the shell: `grep --include='*.ts'`, `find . -name '*.kt'`, `rg -g '*.md'`.
- Don't guess file names. Unless you have already seen a path in this session, list it first (`rg --files <dir>` or `ls <dir>`), then read it.
- Use absolute paths, or check the current folder before a relative `cd`.
- When you shorten the output of tests, type checks, lint or builds, keep the exit code: `set -o pipefail; pnpm test 2>&1 | tail -40`. Don't use `head` for this, because it can stop the command early.
- "No matches found", "No such file or directory" or a failed test in the output is a failure, even when the command exits with 0. Fix the command and run it again before drawing a conclusion.
