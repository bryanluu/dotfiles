#!/usr/bin/env bash
# Try notify with a fake curl, ssh and notify-send, so nothing is sent
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
failed=0 tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.config/dotfiles"
for fake in curl ssh notify-send osascript; do
  # Each argument on its own line. curl also gets the address on standard input
  printf '#!/usr/bin/env bash\n{ echo %s; printf "[%%s]\\n" "$@"; [ %s != curl ] || cat; } >> "$SENT"\n' "$fake" "$fake" > "$tmp/bin/$fake"
done
chmod +x "$tmp"/bin/*
export HOME=$tmp/home SENT=$tmp/sent PATH=$tmp/bin:$PATH
echo made-up-topic > "$HOME/.config/dotfiles/ntfy-iphone"

run() { : > "$SENT"; common/.local/bin/notify "$@" > "$tmp/out" 2>&1; code=$?; sent=$(cat "$SENT"); }
has() { case $2 in *"$3"*) echo "ok    $1" ;; *) echo "FAIL  $1 (got: $2)"; failed=1 ;; esac; }
lacks() { case $2 in *"$3"*) echo "FAIL  $1 (got: $2)"; failed=1 ;; *) echo "ok    $1" ;; esac; }
refused() { if [ "$code" != 0 ] && [ -z "$sent" ]; then echo "ok    $1"; else echo "FAIL  $1 (code $code, sent: $sent)"; failed=1; fi; }

run iphone "Done"
has "phone: sends the text" "$sent" "[Done]"
has "phone: to its topic" "$sent" "https://ntfy.sh/made-up-topic"
lacks "phone: no link unless asked" "$sent" "Click:"
run iphone --title Hello --link https://example.com/a "Done"
has "phone: tapping opens the link" "$sent" "[Click: https://example.com/a]"
has "phone: keeps the title" "$sent" "[Title: Hello]"
has "phone: the text stays as it was" "$sent" "[Done]"
run here --link https://example.com/a "Done"
has "computer: shows the link under the text" "$sent" "Done
https://example.com/a"
run iphone --link example.com "Done"; refused "refuses a link without https://"
run iphone --link $'https://example.com\nTitle: x' "Done"; refused "refuses a link that adds a header"
run iphone --link https://example.com; refused "refuses a link with no text"
exit $failed
