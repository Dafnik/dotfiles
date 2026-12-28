# Vite+ bin (https://viteplus.dev)
for f in "$HOME/.config/vite-plus/env" "$HOME/.vite-plus/env"; do
    [ -f "$f" ] && . "$f" && break
done

# Claude Code: pass unmatched globs through (e.g. grep --include=*.ts) instead of aborting the command
[[ -n $CLAUDECODE ]] && setopt nonomatch
