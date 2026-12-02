# linux-gaming-boost

AMD RDNA3 (RX 7600, 8 GB) + CachyOS + KDE Plasma (Wayland) + Steam/Proton üçün oyun performansı ayarları.
Bir kliklə istənilən Windows oyununa **FSR 4**, **FSR Frame Generation**, **Reflex → XeLL** və VRAM qoruması tətbiq edir.

## Nə var

| Fayl | Nə edir |
|---|---|
| `bin/game-boost` | Oyuna OptiScaler + hazır ayarlar qurur, FSR 4 DLL-ini (`amdxcffx64.dll`) və DLSS girişi üçün `nvngx.dll`-i Proton prefix-inə qoyur, Launch Options-u clipboard-a kopyalayır. Anti-cheat-li oyunlarda dayanır. `--remove` ilə geri qaytarır. |
| `bin/game-vram-mode` | gamemode tərəfindən çağırılır: oyun fokusda olanda `plasmashell`-i dayandırır (VRAM boşalır), Alt+Tab-da geri qaytarır (KWin fokus izləyicisi). |
| `config/gamemode.ini` | `game-vram-mode`-u oyun başlayanda/bitəndə işə salır. |
| `config/MangoHud/MangoHud.conf` | FPS, frametime, GPU/CPU/VRAM overlay. Sağ Shift+F12 göstər/gizlət, Sol Shift+F2 log. |
| `templates/OptiScaler.ini` | FSR 3.1 → FSR 4 (INT8, RDNA3 üçün), DX11-də `fsr31_12`, FSR FG + HUDFix, `SkipResizeBuffers`, 174 FPS limit (Reflex əsaslı), Home = menyu. |
| `templates/fakenvapi.ini` | Reflex həmişə açıq (`force_reflex=2`) — AMD-də XeLL/LatencyFlex-ə yönləndirilir. |
| `desktop/` | Proqramlar menyusunda "Game Boost" + Dolphin sağ klik menyusu. |

## Quraşdırma

```bash
git clone https://github.com/Really-y/linux-gaming-boost.git
cd linux-gaming-boost
./install.sh
```

Lazım olanlar:
- [OptiScaler](https://github.com/optiscaler/OptiScaler/releases) → `~/Games/OptiScaler/` qovluğuna aç (repoya daxil deyil — üçüncü tərəf binary-ləridir)
- `gamemode mangohud zenity qt6-tools (qdbus6) wl-clipboard`
- VRAM prioriteti üçün (CachyOS): `dmemcg-booster plasma-foreground-booster`

## İstifadə

1. Menyudan **Game Boost** aç → oyunu seç (və ya Dolphin-də exe/qovluğa sağ klik → Game Boost).
2. Kopyalanan sətri Steam → oyun → Properties → **Launch Options**-a yapışdır:
   ```
   WINEDLLOVERRIDES="dxgi=n,b" gamemoderun mangohud %command%
   ```
3. Oyunda: Upscaler **DLSS** (Quality), Reflex **On + Boost**, V-Sync **Off**, **Borderless**, Motion Blur **Off**, Dynamic Resolution **Off**.
4. **Home** — OptiScaler menyusu (FSR 4 seçili olsun). **End** — FG aç/bağla.

Geri qaytarmaq: Game Boost-u yenidən aç və eyni oyunu seç, və ya `game-boost --remove "<oyun qovluğu>"`.

## Sistem tövsiyələri

- **Resizable BAR** — BIOS: Above 4G Decoding = Enabled, Re-Size BAR = Enabled, CSM = Disabled. Yoxla: `cat /sys/class/drm/card*/device/mem_info_vis_vram_total` ≈ VRAM ölçüsü olmalıdır.
- **FreeSync** — `kscreen-doctor output.DP-1.vrrpolicy.automatic`
- **Proton** — NTSYNC üçün GE-Proton və ya Proton 11 (Proton 10-da `PROTON_USE_NTSYNC` təsirsizdir).
- Oyun zamanı VRAM yeyən proqramları bağla (Electron/WebKit tətbiqləri, brauzer); Steam → Settings → Interface → "GPU accelerated rendering in web views" söndür.

## Məlum məhdudiyyətlər

- **Onlayn / anti-cheat oyunlarında istifadə etmə** (EAC, BattlEye və s.) — ban riski. `game-boost` bunları tapanda dayanır; `--force` yalnız oflayn üçün.
- OptiFG yalnız **DX12**-də işləyir; DX11 oyunlarında yalnız upscaling (FSR 4) olur.
- Proton altında **Anti-Lag 2 yoxdur** — fakenvapi Reflex-i XeLL/LatencyFlex-ə yönləndirir.
- RDNA3-də FSR 4 INT8 modeli ilə işləyir, FSR 3.1-dən ağırdır; FPS azdırsa Home menyusunda FSR 3.1 seç.
- Oyunun öz menyusundakı ayarlar və Steam Launch Options avtomatik dəyişdirilmir.
