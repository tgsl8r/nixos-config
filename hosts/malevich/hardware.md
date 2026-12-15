# malevich hardware

Captured 2026-12-11 from the machine itself (`/sys/class/dmi/id`, `lscpu`,
`lspci -nn`, `lsusb`, EDID, `/proc/bus/input/devices`). Serial numbers omitted.

## System

| Field | Value |
|---|---|
| Vendor | Lenovo |
| Model | ThinkPad T14s Gen 6 (**AMD** variant; not the Snapdragon one) |
| Machine type / product name | 21M1 (`21M1CTO1WW`, CTO build) |
| Board name | `21M1CTO1WW` |
| Firmware (BIOS) | R2NET46W, version 1.20, dated 2026-05-26 |
| TPM | TPM 2.0 |

## CPU

| Field | Value |
|---|---|
| Model | AMD Ryzen AI 7 PRO 360 w/ Radeon 880M |
| Microarchitecture | Zen 5 / Zen 5c (Strix Point) |
| Family / model / stepping | 26 / 36 / 0 |
| Cores / threads | 8 cores, 16 threads, 1 socket |
| Cache | L1d 384 KiB (8×), L1i 256 KiB (8×), L2 8 MiB (8×), L3 16 MiB (2×) |
| Core types | 3 × Zen 5 + 5 × Zen 5c (amd-pstate max frequency 5.09 GHz on 6 logical CPUs, 3.32 GHz on 10) |
| Base / lowest non-linear frequency | 2.0 GHz / 623 MHz |
| Platform profile handlers | `amd-pmf` and `thinkpad-acpi`, both offering `low-power balanced performance` |
| Sleep states | s2idle only (no S3) |
| Battery charge control | `charge_control_start/end_threshold` and `charge_behaviour` (auto / inhibit-charge / force-discharge) |

## Memory

| Field | Value |
|---|---|
| Installed RAM | 64 GB (≈61.9 GiB usable; some is reserved for the iGPU) |

## GPU / display

| Field | Value |
|---|---|
| GPU | AMD Radeon 880M (Strix, RDNA 3.5, integrated) `[1002:150e]` rev d2 |
| Internal panel | 14" (30 × 19 cm), 1920×1200 @ 60 Hz, 16:10, panel part `NE140WUM-N6G` (EDID vendor LEN, product 403a, made 2024) |
| Connector | `eDP-1` |

## NPU

| Field | Value |
|---|---|
| NPU | AMD XDNA 2 Neural Processing Unit `[1022:17f0]` rev 10 (shows up as `/dev/accel/accel0`) |

## Storage

| Field | Value |
|---|---|
| NVMe controller | SanDisk / WD SN530-class, DRAM-less `[15b7:5009]` rev 01 |
| Drive model | WDC WDS500G2B0C-00PXH0 (WD Blue SN550, 500 GB) |
| Capacity | 976,773,168 sectors × 512 B = 500.1 GB |

## Networking

| Field | Value |
|---|---|
| Wi-Fi | Qualcomm FastConnect 7800 / WCN785x, Wi-Fi 7 (802.11be), 320 MHz, 2×2 `[17cb:1107]` rev 01 |
| Bluetooth | Same WCN785x combo chip, attached over USB `[0489:e0fc]` (Foxconn / Hon Hai) |
| Built-in Ethernet | None |

## Audio

| Field | Value |
|---|---|
| HDMI/DP audio | AMD Radeon HD Audio Controller `[1002:1640]` |
| Analog codec | AMD Ryzen HD Audio Controller `[1022:15e3]` (headphone jack + mic) |
| Audio coprocessor (ACP) | AMD ACP `[1022:15e2]` rev 70 (digital microphones) |
| Mute / mic-mute LEDs | `platform::mute`, `platform::micmute` |

## USB / Thunderbolt

| Field | Value |
|---|---|
| USB4 / Thunderbolt | 2 × AMD Strix USB4 NHI controllers `[1022:151c]`, `[1022:151d]` |
| xHCI | AMD Strix USB 3.1 xHCI `[1022:151e]`, `[1022:151f]`, `[1022:151a]`, `[1022:151b]` |

## Input and built-in devices

| Device | Detail |
|---|---|
| Keyboard | Built-in PS/2 keyboard ("AT Translated Set 2 keyboard"), with backlight (`tpacpi::kbd_backlight`) |
| TrackPoint | Elan TrackPoint (`TPPS/2 Elan TrackPoint`) |
| Touchpad | ELAN0676:00, I²C HID `04F3:3195` |
| Fingerprint reader | Goodix `[27c6:6594]` (USB) |
| Camera | Syntek Integrated Camera `[174f:11af]` (USB) |
| ThinkPad hotkeys | `ThinkPad Extra Buttons` (thinkpad_acpi) |
| Lid / power / sleep | Lid switch, power button, sleep button present |
| ThinkPad LEDs | `tpacpi::power`, `tpacpi::standby`, `tpacpi::thinkvantage`, `tpacpi::lid_logo_dot` |
| Internal USB hub | Genesys Logic `[05e3:0610]` |

## Other platform devices

| Device | Detail |
|---|---|
| Security processor | AMD CCP/ASP (PSP) `[1022:17e0]` |
| SMBus | AMD FCH SMBus `[1022:790b]` rev 71 |
| LPC | AMD FCH LPC bridge `[1022:790e]` rev 51 |

## Battery

| Field | Value |
|---|---|
| Model | 5B11H56405 (Sunwoda) |
| Chemistry | Li-polymer |
| Design capacity | 58.0 Wh |
| Full charge at capture time | 57.3 Wh |

## Desk peripherals (connected at capture time)

These were attached through an external hub/dock, not built in.

| Device | Detail |
|---|---|
| External monitor | AOC U34E2M, 34" ultrawide, 3440×1440 @ ~60 Hz, over DisplayPort (`DP-2`) |
| Dock / hub | VIA Labs VL817/VL813 USB 3 hubs `[2109:0817]`, `[2109:0813]`, USB-C billboard device `[2109:8888]`; Terminus `[1a40:0801]` and Realtek RTS5411 `[0bda:5411]` hubs |
| Wired Ethernet | Realtek RTL8153 Gigabit USB adapter `[0bda:8153]` |
| SD card reader | Genesys Logic `[05e3:0749]` |
| Audio interface | RME Babyface `[0424:3fb7]` |
| Keyboard | Keychron K3 Max `[3434:0a30]`, also through a Keychron Link 2.4 GHz receiver `[3434:d030]` |
| Mouse | Logitech M315/M235 on a Unifying receiver `[046d:c52b]` |
