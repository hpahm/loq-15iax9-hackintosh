<p align="center">
  <a href="README.md"><img src="https://img.shields.io/badge/Language-Tiếng_Việt-blue?style=for-the-badge" alt="Tiếng Việt"></a>
  <a href="README.en.md"><img src="https://img.shields.io/badge/Language-English-red?style=for-the-badge" alt="English"></a>
</p>

# Lenovo LOQ 15IAX9 (83GS) — macOS Sequoia 15.8.3 Hackintosh

Cấu hình OpenCore **hoạt động đầy đủ** cho **Lenovo LOQ 15IAX9 (Type 83GS)** chạy **macOS Sequoia 15.8.3** với **NullMoth NVIDIA Driver 3.4.1 (1401)**.

> [!IMPORTANT]
> **SMBIOS đã được làm sạch** (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM` đã thay bằng giá trị mẫu). Hãy tự tạo bộ serial riêng bằng [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) trước khi boot và đăng nhập Apple ID / iCloud.

---

## Cấu hình phần cứng

| Thành phần | Chi tiết |
| :--- | :--- |
| **Máy** | Lenovo LOQ 15IAX9 (Type 83GS) |
| **CPU** | Intel Core i5-12450HX (Alder Lake-HX, 12th Gen) |
| **RAM** | 16 GB DDR5 4800 MHz |
| **dGPU** | NVIDIA GeForce RTX 2050 Laptop 4 GB (`10DE:25ED`) |
| **iGPU** | Intel UHD Graphics (`8086:468B`) — tắt qua BIOS Discrete Graphic |
| **Wi-Fi / BT** | Realtek RTL8852BE Wi-Fi 6 (`10EC:B852`) |
| **Ethernet** | Realtek RTL8111 Gigabit |
| **Touchpad** | ELAN06FA (`PNP0C50`) trên `I2C0` (`pci8086,7acc`) + `GPI0` (`INTC1056`) |
| **OS** | macOS Sequoia 15.8.3 (`x86_64`) |
| **SMBIOS** | `MacBookPro16,2` |

---

## Trạng thái hoạt động

| Tính năng | Trạng thái | Ghi chú |
| :--- | :---: | :--- |
| **RTX 2050 4 GB (Metal)** | ✅ | NullMoth Driver `3.4.1` + BIOS **Discrete Graphic** |
| **Chỉnh độ sáng & phím Fn** | ✅ | `nvrmacpibl=1` + `BrightnessKeys.kext` + `SSDT-PNLF.aml` |
| **Wi-Fi (RTL8852BE)** | ✅ | `AirPort_RTW89 v0.8.5` + `AirPortRTW89Front.kext` |
| **Bluetooth (RTL8852BE)** | ✅ | `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **Touchpad (ELAN06FA)** | ✅ | `VoodooI2C 2.9.1` (`0x7acc8086`) + `VoodooGPIOAlderLakeS` (`INTC1056`) + `SSDT-TPAD.aml` (`HID2 = One`, `I2cSerialBusV2 0x15`) + `VoodooI2CHID` |
| **Ethernet (RTL8111)** | ✅ | `RealtekRTL8111.kext` |
| **Âm thanh (Realtek)** | ✅ | `AppleALC.kext` (`layout-id = 100`) |
| **Bàn phím** | ✅ | `VoodooPS2Controller.kext` + `VoodooPS2Keyboard.kext` |
| **Pin & phím Lenovo** | ✅ | `SMCBatteryManager.kext` + `YogaSMC.kext` |
| **Boot từ SSD rời (JMicron)** | ✅ | `Kernel → Quirks → SetApfsTrimTimeout = 0` để tránh vòng lặp reset USB |
| **Sleep / Wake** | ⚠️ | Nên đặt `hibernatemode 0` (hoặc `sleep 0` nếu wake bị treo) — xem mục bên dưới |

---

## Thiết lập BIOS bắt buộc

- **Graphic Device**: `Discrete Graphic` (dGPU Only — **bắt buộc** để màn hình nối thẳng vào RTX 2050, tránh lỗi 7 MB VRAM)
- **Above 4G Decoding**: `Enabled`
- **CSM Support**: `Disabled`
- **Secure Boot**: `Disabled`

---

## Các thiết lập chính trong `EFI/OC/config.plist`

### `boot-args`
```text
-v debug=0x100 keepsyms=1 ctrsmt=full nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 nvrmacpibl=1 -vi2c-force-polling
```

### Bảo mật, Quirks & Debug
- `csr-active-config`: `430a0000` (`0x0A43`)
- `Misc → Security → SecureBootModel`: `Disabled`
- `Misc → Debug → Target`: `67` (ghi log OpenCore ra phân vùng EFI)
- `Kernel → Quirks → SetApfsTrimTimeout`: `0` *(fix lỗi vòng lặp `trim'ing failed w/: 5` + reset USB trên box NVMe JMicron `0x152d:0x0583`)*

### `DeviceProperties → Add`
- `PciRoot(0x0)/Pci(0x1c,0x0)/Pci(0x0,0x0)`: `built-in = <01>`
- `PciRoot(0x0)/Pci(0x1f,0x3)`: `layout-id = 100`
- *(Đã xóa `PciRoot(0x0)/Pci(0x2,0x0)` của Intel iGPU)*

### Thứ tự kext quan trọng (`Kernel → Add`)
1. **Wi-Fi (`AirPort_RTW89`):**
   `Lilu.kext` → `IOSkywalkFamily.kext` → `IO80211FamilyLegacy.kext` → `AMFIPass.kext` → `AirPort_RTW89.kext` → `AirPort_RTW89.kext/Contents/PlugIns/AirPortRTW89Front.kext`
   *(Kèm `Kernel → Block`: chặn `com.apple.iokit.IOSkywalkFamily`, `Strategy: Exclude`, `MinKernel: 23.0.0`)*
2. **Touchpad (`VoodooI2C`):**
   `VoodooI2CServices.kext` → `VoodooGPIO.kext` (`VoodooGPIOAlderLakeS`) → `VoodooInput.kext` → `VoodooI2C.kext` → `VoodooI2CHID.kext`
3. **Kexts đã tắt (`Enabled: false`):**
   - `IO80211FamilyLegacy.kext/Contents/PlugIns/AirPortBrcmNIC.kext`
   - `UTBDefault.kext`
   - `VoodooPS2Controller.kext/Contents/PlugIns/VoodooInput.kext`
   - `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Mouse.kext`
   - `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Trackpad.kext`
   - `WhateverXe.kext`

---

## Cài đặt Touchpad `ELAN06FA` (đã fix hoàn chỉnh)
Xem chi tiết kỹ thuật tại [`docs/TOUCHPAD-STATUS.md`](docs/TOUCHPAD-STATUS.md). Tóm tắt:
1. Thêm `0x7acc8086&0xFFFCFFFF` vào `VoodooI2CPCILakeController` trong `VoodooI2C.kext/Contents/Info.plist`.
2. Build `VoodooGPIO.kext` hỗ trợ `INTC1056` (`VoodooGPIOAlderLakeS`) từ [victorwitkamp/VoodooGPIO](https://github.com/victorwitkamp/VoodooGPIO).
3. Đưa [`EFI/OC/ACPI/SSDT-TPAD.aml`](EFI/OC/ACPI/SSDT-TPAD.aml) vào `EFI/OC/ACPI/` và đổi `TPAD._CRS` → `XCRS` trong `DSDT.aml` (đảm bảo `HID2 = One` cho `ELAN06FA` + trả thẳng `I2cSerialBusV2 (0x0015, 400kHz)` + `GpioInt (0x01C7)`).
4. Trong macOS: **System Settings → Trackpad → Point & Click** → bật **Tap to click**.

---

## Khắc phục lỗi Sleep / Wake treo máy
Trên macOS Sequoia với `MacBookPro16,2` (mặc định `hibernatemode 3`), NullMoth và `AirPort_RTW89` chưa hỗ trợ Hibernate (`hibernatemode 3/25`):
```bash
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0
```
Nếu máy vẫn không wake lại được sau S3, tắt system sleep (vẫn cho tắt màn hình bình thường):
```bash
sudo pmset -a sleep 0
```

---

## Tham khảo & Credits
- **Cấu hình & kiểm thử trên Lenovo LOQ 15IAX9 (83GS):** [hpahm](https://github.com/hpahm)
- [nullmoth/nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver) & [nullmoth/1401](https://github.com/nullmoth/1401)
- [FranciumOS-org/Airport_RTW89](https://github.com/FranciumOS-org/Airport_RTW89)
- [VoodooI2C/VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)
- [victorwitkamp/VoodooGPIO](https://github.com/victorwitkamp/VoodooGPIO) & [Ammarrrrrrr/legion-pro5-hackintosh](https://github.com/Ammarrrrrrr/legion-pro5-hackintosh)
- [Acidanthera](https://github.com/acidanthera) (OpenCore, Lilu, VirtualSMC, AppleALC, VoodooPS2, BlueToolFixup, BrightnessKeys, RestrictEvents, NVMeFix)
