#!/usr/bin/env bash
# linux-gaming-boost quraşdırıcısı (istifadəçi səviyyəsində, sudo lazım deyil)
set -euo pipefail
cd "$(dirname "$0")"

backup() { [ -e "$1" ] && cp -a "$1" "$1.bak.$(date +%s)" && echo "  ehtiyat: $1.bak.*"; return 0; }
put() {  # put <mənbə> <hədəf>
    mkdir -p "$(dirname "$2")"
    backup "$2"
    sed "s|@HOME@|$HOME|g" "$1" > "$2"
    echo "✔ $2"
}

put bin/game-boost                      "$HOME/.local/bin/game-boost"
put bin/game-vram-mode                  "$HOME/.local/bin/game-vram-mode"
chmod +x "$HOME/.local/bin/game-boost" "$HOME/.local/bin/game-vram-mode"
put config/gamemode.ini                 "$HOME/.config/gamemode.ini"
put config/MangoHud/MangoHud.conf       "$HOME/.config/MangoHud/MangoHud.conf"
put templates/OptiScaler.ini            "$HOME/.local/share/game-boost/OptiScaler.ini"
put templates/fakenvapi.ini             "$HOME/.local/share/game-boost/fakenvapi.ini"
put desktop/game-boost.desktop          "$HOME/.local/share/applications/game-boost.desktop"
put desktop/game-boost-servicemenu.desktop "$HOME/.local/share/kio/servicemenus/game-boost.desktop"
chmod +x "$HOME/.local/share/kio/servicemenus/game-boost.desktop"
mkdir -p "$HOME/Documents/mangohud_logs"

echo
[ -f "$HOME/Games/OptiScaler/OptiScaler.dll" ] || \
    echo "! OptiScaler tapılmadı: https://github.com/optiscaler/OptiScaler/releases → $HOME/Games/OptiScaler/ qovluğuna aç"
for c in gamemoderun mangohud zenity qdbus6 wl-copy; do
    command -v "$c" >/dev/null || echo "! '$c' quraşdırılmayıb"
done
echo
echo "Tövsiyə olunan sistem paketləri (CachyOS):"
echo "  sudo pacman -S gamemode mangohud zenity dmemcg-booster plasma-foreground-booster"
echo "FreeSync: kscreen-doctor output.<DP-1>.vrrpolicy.automatic"
