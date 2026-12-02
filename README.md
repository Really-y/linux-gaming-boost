# linux-gaming-boost

AMD RDNA3 (RX 7600, 8 GB) + CachyOS + KDE Plasma (Wayland) + Steam/Proton üçün oyun performansı ayarları.
Bir kliklə istənilən Windows oyununa **FSR 4**, **FSR Frame Generation**, **Reflex → XeLL** və VRAM qoruması tətbiq edir.

## Nə var

| Fayl | Nə edir |
|---|---|
| `bin/game-boost` | Oyuna OptiScaler + hazır ayarlar qurur, FSR 4 DLL-ini (`amdxcffx64.dll`) və DLSS girişi üçün `nvngx.dll`-i Proton prefix-inə qoyur, Launch Options-u clipboard-a kopyalayır. Anti-cheat-li oyunlarda dayanır. `--remove` ilə geri qaytarır. |
| `bin/game-vram-mode` | **İstəyə bağlı, defolt olaraq söndürülü.** Oyun fokusda olanda `plasmashell`-i dayandırır, Alt+Tab-da geri qaytarır (KWin fokus izləyicisi). Testdə oyun zamanı plasmashell-i dalbadal yenidən başladıb FPS düşüşü yaratdı, qazancı isə kiçikdir (~200 MB), ona görə deaktivdir. |
| `config/gamemode.ini` | `game-vram-mode` çağırışları şərh kimi işarələnib (`;start=`, `;end=`). Aktivləşdirmək üçün `;` işarələrini sil. |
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

### 1. Sistemi yenilə və yenidən başlat

```bash
sudo pacman -Syu
```

Yeni kernel, Mesa (RADV driveri) və Plasma yalnız **yenidən başladandan sonra** işə düşür.
`plasma-foreground-booster` Qt versiyası uyğun olmadıqda başlamır (`Qt_6.x not found`) — tam yeniləmə bunu həll edir.

### 2. Resizable BAR (ReBAR) — ən böyük pulsuz qazanc

ReBAR söndürülü olanda CPU ekran kartının yaddaşına yalnız 256 MB-lıq "pəncərədən" baxır; açılanda bütün VRAM-a birbaşa çıxış alır. DX12 oyunlarında (vkd3d-proton) adətən FPS artımı verir.

**Yoxla:**
```bash
cat /sys/class/drm/card*/device/mem_info_vis_vram_total   # 268435456 (256 MB) = söndürülüb, ≈8 GB = açıqdır
```

**BIOS-da aç** (nümunə: ASUS B450/B550, AMI BIOS):
1. Yenidən başladanda **Del** / **F2** → BIOS. **F7** = Advanced Mode.
2. **Advanced → PCI Subsystem Settings**
   - **Above 4G Decoding → Enabled**
   - **Re-Size BAR Support → Auto / Enabled**
3. **Boot → CSM (Compatibility Support Module) → Disabled**
4. **F10** — yadda saxla və çıx.

> ⚠️ CSM-i yalnız sistem **UEFI** rejimində quraşdırılıbsa söndür (`[ -d /sys/firmware/efi ] && echo UEFI`). Açılmasa, BIOS-a qayıdıb CSM-i yenidən Enabled et.
> Re-Size BAR seçimi yoxdursa, anakartın BIOS-unu yenilə (ASUS B450 üçün Ryzen 5000 dəstəyi ilə gəlib).

### 3. FreeSync / VRR

```bash
kscreen-doctor -o | grep -i vrr                       # vəziyyət
kscreen-doctor output.DP-1.vrrpolicy.automatic        # yalnız tam ekran oyunlarda
```

FreeSync açıqdırsa oyunda **V-Sync-i söndür** — V-Sync FPS-i 180/90/60 pillələrinə kilidləyir və Alt+Tab-dan sonra aşağı pillədə qala bilir.

### 4. Proton

- **GE-Proton** və ya **Proton 11** seç (Steam → Properties → Compatibility). NTSYNC orada defolt aktivdir və vkd3d-proton daha yenidir.
- Proton 10-da `PROTON_USE_NTSYNC` / `PROTON_ENABLE_WAYLAND` **təsirsizdir**.

### 5. VRAM (8 GB kartlar)

- `dmemcg-booster` + `plasma-foreground-booster` — aktiv pəncərədəki oyuna VRAM prioriteti verir (CachyOS kerneli `dmem` cgroup-u dəstəkləyir).
- Oyun zamanı VRAM yeyən proqramları bağla: Electron/WebKit tətbiqləri, brauzer, Discord (və ya onlarda hardware acceleration-ı söndür).
- Steam → Settings → Interface → **"GPU accelerated rendering in web views"** — söndür (~300 MB).
- Yoxla: `cat /sys/class/drm/card*/device/mem_info_vram_used`
- Animasiyalı divar kağızları plasmashell-in VRAM istifadəsini zamanla şişirdə bilər. Bu halda oyundan əvvəl plasmashell-i bir dəfə yenidən başlat: `systemctl --user restart plasma-plasmashell`. Oyun zamanı onu dayandırıb-başlatmaq (`game-vram-mode`) FPS düşüşü yaradır.

### 6. Oyun daxili ayarlar

| Ayar | Dəyər | Niyə |
|---|---|---|
| Upscaler | **DLSS — Quality** | OptiScaler DLSS girişini FSR 4-ə çevirir |
| Reflex | **On + Boost** | fakenvapi → XeLL (gecikmə azaltma) |
| V-Sync | **Off** | FreeSync onu əvəz edir |
| Pəncərə | **Borderless** | Exclusive fullscreen + FG Alt+Tab-da donmaya səbəb olur |
| Motion Blur | **Off** | FG/upscaler artefaktlarını gücləndirir |
| Dynamic Resolution | **Off** | Kəskinlik daim dəyişir, FSR 4 ilə toqquşur |

### Performansı ölç

MangoHud-da **Sol Shift + F2** — 60 saniyəlik log `~/Documents/mangohud_logs/`-a yazılır. FSR 4 və FSR 3.1-i (Home menyusu) eyni yerdə ölçüb müqayisə et.

## Məlum məhdudiyyətlər

- **Onlayn / anti-cheat oyunlarında istifadə etmə** (EAC, BattlEye və s.) — ban riski. `game-boost` bunları tapanda dayanır; `--force` yalnız oflayn üçün.
- OptiFG yalnız **DX12**-də işləyir; DX11 oyunlarında yalnız upscaling (FSR 4) olur.
- Proton altında **Anti-Lag 2 yoxdur** — fakenvapi Reflex-i XeLL/LatencyFlex-ə yönləndirir.
- RDNA3-də FSR 4 INT8 modeli ilə işləyir, FSR 3.1-dən ağırdır; FPS azdırsa Home menyusunda FSR 3.1 seç.
- Oyunun öz menyusundakı ayarlar və Steam Launch Options avtomatik dəyişdirilmir.
