#!/data/data/com.termux/files/usr/bin/bash
BACKUP="$HOME/.neon-pro-max-backups"
CONFIG="$HOME/.config/fish/config.fish"
COLORS="$HOME/.termux/colors.properties"

echo "=== NEON PRO MAX REMOVER ==="
read -r -p "Wirklich entfernen? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0

if [ -d "$BACKUP" ]; then
  CONFIG_BACKUP=$(find "$BACKUP" -type f -name 'config.fish*' | head -n 1)
  COLORS_BACKUP=$(find "$BACKUP" -type f -name 'colors.properties*' | head -n 1)

  if [ -n "$CONFIG_BACKUP" ]; then
    mkdir -p "$(dirname "$CONFIG")"
    cp "$CONFIG_BACKUP" "$CONFIG"
  else
    rm -f "$CONFIG"
  fi

  if [ -n "$COLORS_BACKUP" ]; then
    mkdir -p "$(dirname "$COLORS")"
    cp "$COLORS_BACKUP" "$COLORS"
  else
    rm -f "$COLORS"
  fi
else
  echo "Kein Backup gefunden."
  exit 1
fi

echo "NEON PRO MAX wurde entfernt."
echo "Bitte Termux neu starten."