INSTALLER_DIR="$(cd "$(dirname "$0")" && pwd)"
SHARE_DIR="$HOME/.local/share/42l"
BIN_DIR="$HOME/.local/bin"

rm -r "$SHARE_DIR"
mkdir -p "$BIN_DIR" "$SHARE_DIR"

cp -a "$INSTALLER_DIR/share/." "$SHARE_DIR"

cp -a "$INSTALLER_DIR/bin/42l.sh" "$BIN_DIR/42l"
chmod +x "$BIN_DIR/42l"

cp -a "$INSTALLER_DIR/bin/42l.sh" "$BIN_DIR/ftl"
chmod +x "$BIN_DIR/ftl"

printf "\033[1;32m42l installed!\033[0m\n"
