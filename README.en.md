<p align="center">
  <a href="README.md"><img src="https://img.shields.io/badge/Language-Tiếng_Việt-blue?style=for-the-badge" alt="Tiếng Việt"></a>
  <a href="README.en.md"><img src="https://img.shields.io/badge/Language-English-red?style=for-the-badge" alt="English"></a>
</p>

# Lenovo LOQ 15IAX9 (83GS) — macOS Sequoia 15.8.3 Hackintosh

Fully working OpenCore configuration for the **Lenovo LOQ 15IAX9 (Type 83GS)** running **macOS Sequoia 15.8.3** with the **NullMoth NVIDIA Driver 3.4.1 (1401)**.

> [!IMPORTANT]
> **SMBIOS identifiers have been sanitized** (`SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` are replaced with placeholders). Generate your own unique serials with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) before booting and signing in to Apple ID / iCloud.

---

## Hardware Specifications

| Component | Details |
| :--- | :--- |
| **Model** | Lenovo LOQ 15IAX9 (Type 83GS) |
| **CPU** | Intel Core i5-12450HX (Alder Lake-HX, 12th Gen) |
| **RAM** | 16 GB DDR5 4800 MHz |
| **dGPU** | NVIDIA GeForce RTX 2050 Laptop 4 GB (`10DE:25ED`) |
| **iGPU** | Intel UHD Graphics (`8086:468B`) — disabled via BIOS Discrete Graphic mode |
| **Wi-Fi / BT** | Realtek RTL8852BE Wi-Fi 6 (`10EC:B852`) |
| **Ethernet** | Realtek RTL8111 Gigabit |
| **Touchpad** | ELAN06FA (`PNP0C50`) on `I2C0` (`pci8086,7acc`) + `GPI0` (`INTC1056`) |
| **OS** | macOS Sequoia 15.8.3 (`x86_64`) |
| **SMBIOS** | `MacBookPro16,2` |

---

## Working Status

| Feature | Status | Notes |
| :--- | :---: | :--- |
| **RTX 2050 4 GB (Metal)** | ✅ | NullMoth Driver `3.4.1` + BIOS **Discrete Graphic** |
| **Brightness & Fn keys** | ✅ | `nvrmacpibl=1` + `BrightnessKeys.kext` + `SSDT-PNLF.aml` |
| **Wi-Fi (RTL8852BE)** | ✅ | `AirPort_RTW89 v0.8.5` + `AirPortRTW89Front.kext` |
| **Bluetooth (RTL8852BE)** | ✅ | `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **Touchpad (ELAN06FA)** | ✅ | `VoodooI2C 2.9.1` (`0x7acc8086`) + `VoodooGPIOAlderLakeS` (`INTC1056`) + `SSDT-TPAD.aml` (`HID2 = One`, `I2cSerialBusV2 0x15`) + `VoodooI2CHID` |
| **Ethernet (RTL8111)** | ✅ | `RealtekRTL8111.kext` |
| **Audio (Realtek)** | ✅ | `AppleALC.kext` (`layout-id = 100`) |
| **Keyboard** | ✅ | `VoodooPS2Controller.kext` + `VoodooPS2Keyboard.kext` |
| **Battery & Lenovo hotkeys** | ✅ | `SMCBatteryManager.kext` + `YogaSMC.kext` |
| **External SSD boot (JMicron)** | ✅ | `Kernel → Quirks → SetApfsTrimTimeout = 0` prevents USB reset loops |
| **Sleep / Wake** | ⚠️ | Use `hibernatemode 0` (or `sleep 0` if wake hangs) — see section below |

---

## Required BIOS Settings

- **Graphic Device**: `Discrete Graphic` (dGPU Only — **required** so the internal panel connects directly to the RTX 2050 and avoids 7 MB VRAM)
- **Above 4G Decoding**: `Enabled`
- **CSM Support**: `Disabled`
- **Secure Boot**: `Disabled`

---

## Key `EFI/OC/config.plist` Settings

### `boot-args`
```text
-v debug=0x100 keepsyms=1 ctrsmt=full nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 nvrmacpibl=1 -vi2c-force-polling
```

### Security, Quirks & Debug
- `csr-active-config`: `430a0000` (`0x0A43`)
- `Misc → Security → SecureBootModel`: `Disabled`
- `Misc → Debug → Target`: `67` (saves OpenCore boot logs to the EFI partition)
- `Kernel → Quirks → SetApfsTrimTimeout`: `0` *(fixes `trim'ing failed w/: 5` + repeated USB reset loops on JMicron `0x152d:0x0583` NVMe-to-USB enclosures)*

### `DeviceProperties → Add`
- `PciRoot(0x0)/Pci(0x1c,0x0)/Pci(0x0,0x0)`: `built-in = <01>`
- `PciRoot(0x0)/Pci(0x1f,0x3)`: `layout-id = 100`
- *(Removed unused Intel iGPU entry `PciRoot(0x0)/Pci(0x2,0x0)`)*

### Important Kext Load Order (`Kernel → Add`)
1. **Wi-Fi (`AirPort_RTW89`):**
   `Lilu.kext` → `IOSkywalkFamily.kext` → `IO80211FamilyLegacy.kext` → `AMFIPass.kext` → `AirPort_RTW89.kext` → `AirPort_RTW89.kext/Contents/PlugIns/AirPortRTW89Front.kext`
   *(With `Kernel → Block`: exclude `com.apple.iokit.IOSkywalkFamily`, `Strategy: Exclude`, `MinKernel: 23.0.0`)*
2. **Touchpad (`VoodooI2C`):**
   `VoodooI2CServices.kext` → `VoodooGPIO.kext` (`VoodooGPIOAlderLakeS`) → `VoodooInput.kext` → `VoodooI2C.kext` → `VoodooI2CHID.kext`
3. **Disabled kexts (`Enabled: false`):**
   - `IO80211FamilyLegacy.kext/Contents/PlugIns/AirPortBrcmNIC.kext`
   - `UTBDefault.kext`
   - `VoodooPS2Controller.kext/Contents/PlugIns/VoodooInput.kext`
   - `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Mouse.kext`
   - `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Trackpad.kext`
   - `WhateverXe.kext`

---

## `ELAN06FA` Touchpad Fix (Solved)
See full technical notes in [`docs/TOUCHPAD-STATUS.md`](docs/TOUCHPAD-STATUS.md). Summary:
1. Add `0x7acc8086&0xFFFCFFFF` to `VoodooI2CPCILakeController` in `VoodooI2C.kext/Contents/Info.plist`.
2. Build `VoodooGPIO.kext` with `INTC1056` support (`VoodooGPIOAlderLakeS`) from [victorwitkamp/VoodooGPIO](https://github.com/victorwitkamp/VoodooGPIO).
3. Place [`EFI/OC/ACPI/SSDT-TPAD.aml`](EFI/OC/ACPI/SSDT-TPAD.aml) in `EFI/OC/ACPI/` and rename `TPAD._CRS` → `XCRS` in `DSDT.aml` (sets `HID2 = One` for `ELAN06FA` and returns `I2cSerialBusV2 (0x0015, 400kHz)` + `GpioInt (0x01C7)` directly).
4. In macOS: **System Settings → Trackpad → Point & Click** → enable **Tap to click**.

---

## Sleep / Wake Workaround
On macOS Sequoia with `MacBookPro16,2` (default `hibernatemode 3`), NullMoth and `AirPort_RTW89` do not yet support hibernation (`hibernatemode 3/25`):
```bash
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0
```
If the laptop still fails to wake from S3 sleep, disable system sleep (display sleep continues to work normally):
```bash
sudo pmset -a sleep 0
```

---

## Credits & References
- **Configuration & testing on Lenovo LOQ 15IAX9 (83GS):** [hpahm](https://github.com/hpahm)
- [nullmoth/nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver) & [nullmoth/1401](https://github.com/nullmoth/1401)
- [FranciumOS-org/Airport_RTW89](https://github.com/FranciumOS-org/Airport_RTW89)
- [VoodooI2C/VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)
- [victorwitkamp/VoodooGPIO](https://github.com/victorwitkamp/VoodooGPIO) & [Ammarrrrrrr/legion-pro5-hackintosh](https://github.com/Ammarrrrrrr/legion-pro5-hackintosh)
- [Acidanthera](https://github.com/acidanthera) (OpenCore, Lilu, VirtualSMC, AppleALC, VoodooPS2, BlueToolFixup, BrightnessKeys, RestrictEvents, NVMeFix)
