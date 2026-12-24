# Ghi nhận quá trình fix Touchpad (`ELAN06FA`) — ĐÃ HOÀN TẤT ✅

## Phần cứng trên Lenovo LOQ 15IAX9 (83GS)
- **I2C0:** `pci8086,7acc` (`IOACPIPlane:/_SB/PC00/I2C0@150000`)
- **I2C1:** `pci8086,7acd` (`IOACPIPlane:/_SB/PC00/I2C1@150001`)
- **Touchpad:** `TPAD@1` (`name = ELAN06FA`, `compatible = PNP0C50`, `_STA = 15`, `i2cAddress = 0x15`, `HID2 = 0x01`, `GpioInt pin = 0x01C7`)
- **GPIO:** `GPI0` (`name = INTC1056`, `_STA = 15`)

## 4 nguyên nhân gốc & cách fix dứt điểm

1. **`VoodooI2C.kext` thiếu PCI ID Alder Lake-S (`0x7acc8086`)**
   - Đã thêm `0x7acc8086&0xFFFCFFFF` vào `VoodooI2CPCILakeController` trong `VoodooI2C.kext/Contents/Info.plist`.
   - Đưa `VoodooInput.kext` load **trước** `VoodooI2C.kext` trong `Kernel → Add`.

2. **`VoodooGPIO.kext` bản gốc thiếu `INTC1056`**
   - Chỉ hỗ trợ tới `INTC1055`.
   - Đã build `VoodooGPIO.kext` (`VoodooGPIOAlderLakeS`) từ [victorwitkamp/VoodooGPIO](https://github.com/victorwitkamp/VoodooGPIO) bằng script `tools/trackpad/build-voodoogpio.sh` của [Ammarrrrrrr/legion-pro5-hackintosh](https://github.com/Ammarrrrrrr/legion-pro5-hackintosh) (chỉ cần Apple Command Line Tools + `MacKernelSDK`).

3. **`TPAD._CRS` trả về `SBFI` (`Interrupt 0x58`) thay vì `I2cSerialBusV2` + `DSDT.aml` ghi đè bản patch**
   - Trong `DSDT.aml` (`665206` byte, khác firmware DSDT `665178` byte), OpenCore chỉ patch `_CRS → XCRS` trên DSDT gốc nên `SSDT-TPAD.aml` bị xung đột `AE_ALREADY_EXISTS`.
   - Đã đổi trực tiếp `_CRS` (`0x5F`) → `XCRS` (`0x58`) tại offset `0x9e58f` trong `DSDT.aml` (unique 12-byte pattern `5f43525308a011805b125450`) và cập nhật lại ACPI checksum ở byte `9`.

4. **Thiếu `HID2 = One` trong `SSDT-TPAD.aml`**
   - Trong DSDT gốc, `Name (HID2, Zero)` chỉ được gán thành `0x01` bên trong `TPAD._CRS`.
   - Khi override `_CRS` bằng `SSDT-TPAD.aml`, bắt buộc phải thêm `HID2 = One` để `TPAD._DSM` trả về đúng địa chỉ thanh ghi HID Descriptor (`0x01`) cho `ELAN06FA`.
   - Source đầy đủ: [`EFI/OC/ACPI/SSDT-TPAD.dsl`](../EFI/OC/ACPI/SSDT-TPAD.dsl) (biên dịch sẵn tại [`EFI/OC/ACPI/SSDT-TPAD.aml`](../EFI/OC/ACPI/SSDT-TPAD.aml), 0 Errors / 0 Warnings / 0 Remarks).

## Ghi chú sử dụng
- Dùng kèm `-vi2c-force-polling` để đảm bảo ổn định ngay lập tức (có thể thử bỏ sau để kiểm tra GPIO Interrupt mode).
- Bật **System Settings → Trackpad → Point & Click → Tap to click** để chạm nhẹ thay vì phải nhấn cứng góc dưới.
