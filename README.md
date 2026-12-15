<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="assets/icon-macos-dark.png?v=15" /><img src="assets/icon-macos-light.png?v=15" width="128" height="128" alt="LenSMC Icon" /></picture>
</p>

<h1 align="center">LenSMC</h1>

<p align="center">
  <strong>macOS kernel driver (<code>LenSMC.kext</code>) and companion app (<code>LenSMC.app</code>) for Lenovo laptops.</strong><br/>
  Built on YogaSMC · 65+ model detection · Localized hardware HUD · macOS 13–26 Tahoe.
</p>

<p align="center">
  <a href="https://conradzn.github.io/LenSMC/">Website</a> ·
  <a href="https://github.com/ConradZn/LenSMC/releases/latest">Download</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#overview">Overview</a> ·
  <a href="#installation">Install</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-13%E2%80%9326%20Tahoe-18181B?style=flat-square&logo=apple&logoColor=white" alt="macOS 13–26 Tahoe" />
  <img src="https://img.shields.io/badge/SwiftUI%20%2B%20C%2B%2B%20Kext-Standalone-27272A?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI + C++ Kext" />
  <img src="https://img.shields.io/badge/Languages-EN%20%C2%B7%20CS%20%C2%B7%20SK%20%C2%B7%20DE%20%C2%B7%20ES%20%C2%B7%20IT-3F3F46?style=flat-square" alt="6 Languages" />
  <img src="https://img.shields.io/badge/License-MIT%20%2F%20GPL--2.0-27272A?style=flat-square" alt="MIT / GPL-2.0" />
</p>

---

## Screenshots

<p align="center">
  <img src="docs/screenshots/dashboard.png?v=21" width="880" alt="LenSMC Dashboard" />
  <br/>
  <sub><strong>Dashboard</strong> — Hardware model detection, CPU &amp; battery thermals, charge ring, and quick hardware toggles.</sub>
</p>

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <img src="docs/screenshots/power.png?v=21" width="100%" alt="LenSMC Power and Battery" /><br/>
      <sub><strong>Power &amp; Battery</strong> — Conservation (~60%), Rapid Charge, DYTC thermal profiles (<code>Fn+Q</code>), and <code>AppleSmartBattery</code> telemetry.</sub>
    </td>
    <td align="center" valign="top" width="50%">
      <img src="docs/screenshots/controls.png?v=21" width="100%" alt="LenSMC Controls and HUD" /><br/>
      <sub><strong>Controls &amp; HUD</strong> — 3-level keyboard backlight, Fn Lock, Always-On USB, and localized HUD overlay previews.</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/menubar.png?v=21" width="320" alt="LenSMC Menu Bar Panel" />
  <br/>
  <sub><strong>Menu Bar Panel</strong> — CPU temperature, battery state, DYTC mode, keyboard backlight, and 2×2 quick toggles.</sub>
</p>

---

## Overview

LenSMC continues the **[YogaSMC](https://github.com/zhen-zen/YogaSMC)** driver stack with an updated kernel extension and a rebuilt SwiftUI companion app:

- **Updated `LenSMC.kext` (GPL-2.0)** — Supports IdeaPad/Yoga (`IdeaVPC`/`IdeaSMC`), ThinkPad (`ThinkVPC`/`ThinkSMC`), DYTC v4/v5 (`DYVPC`/`DYSMC`), WMI (`LenWMI`), and HIDD (`LenHIDD`) through macOS 26 Tahoe. `LenSMC.app` also works with an existing `YogaSMC.kext` setup.
- **Accurate hardware identification (65+ models)** — Reads motherboard PCI subsystem fingerprints (`MCHC`, `IGPU`, `GFX0`, `LPCB`, `HDEF`) with Intel vs. AMD platform checks so shared PCH IDs (e.g. `IMEI 17aa:3805`) don't misidentify laptops like the IdeaPad S540-14IWL (`81ND`).
- **Focused interface** — Floating top navigation, compact menu bar panel, and four clear views: *Dashboard*, *Power & Battery*, *Controls*, and *System* (with one-click diagnostics export).
- **Localized HUD overlays** — Full `EN`, `CS`, `SK`, `DE`, `ES`, and `IT` support across the app and every hardware Fn popup (Backlight, `Fn+Q`, Fn Lock, Camera, Mic Mute, Touchpad, Airplane Mode, Yoga Mode).

---

## Installation

### 1. Kernel Driver (`LenSMC.kext`)
1. Download **`LenSMC.kext-v1.0.zip`** from [Releases](https://github.com/ConradZn/LenSMC/releases/latest) and extract `LenSMC.kext`.
2. Copy `LenSMC.kext` into `EFI/OC/Kexts/` (remove older `YogaSMC.kext` if present).
3. Add it to `config.plist → Kernel → Add` **after** `Lilu.kext` (≥ 1.4.5) and `VirtualSMC.kext` (≥ 1.1.4).

### 2. Companion App (`LenSMC.app`)
1. Quit any previous YogaSMC menu bar app.
2. Download **`LenSMC-v1.0.dmg`** from [Releases](https://github.com/ConradZn/LenSMC/releases/latest) and drag `LenSMC.app` to `/Applications`.
3. Open **LenSMC** — system language and laptop model are detected automatically.

---

## Build from Source

Requires macOS 13+ and Xcode Command Line Tools (`swift`, `clang++`):

```bash
git clone https://github.com/ConradZn/LenSMC.git
cd LenSMC

./build_app.sh          # Builds LenSMC.app
./Kext/build_kext.sh    # Fetches locked MacKernelSDK, Lilu & VirtualSMC headers and builds LenSMC.kext
```

---

## License & Credits

- **`LenSMC.app`** (`Sources/`): [MIT License](LICENSE)
- **`LenSMC.kext`** (`Kext/`): [GPL-2.0](Kext/LICENSE) — derived from [YogaSMC](https://github.com/zhen-zen/YogaSMC) by Zhen

<p align="center">
  <a href="https://buymeacoffee.com/ieu8wenfjg"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/ConradZn/ConradZn/main/assets/bmc-readme-banner-dark.png?v=15" /><img src="https://raw.githubusercontent.com/ConradZn/ConradZn/main/assets/bmc-readme-banner-light.png?v=15" width="760" alt="Support ConradZn on Buy Me a Coffee" /></picture></a>
</p>

<p align="center">
  <a href="https://github.com/ConradZn">ConradZn</a> · MIT / GPL-2.0
</p>
