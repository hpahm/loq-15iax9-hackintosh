/*
 * SSDT-TPAD for Lenovo LOQ 15IAX9 (Type 83GS)
 * Fixes ELAN06FA (PNP0C50) on \_SB.PC00.I2C0 (pci8086,7acc) for macOS Sequoia.
 * Author / Maintainer: hpahm (https://github.com/hpahm/loq-15iax9-hackintosh)
 *
 * Requires renaming \_SB.PC00.I2C0.TPAD._CRS -> XCRS in DSDT.aml.
 */
DefinitionBlock ("", "SSDT", 2, "ZPSS", "TPAD", 0x00001000)
{
    External (_SB_.PC00.I2C0, DeviceObj)
    External (_SB_.PC00.I2C0.TPAD, DeviceObj)
    External (_SB_.PC00.I2C0.TPAD.HID2, IntObj)
    External (_SB_.PC00.I2C0.TPAD.XCRS, MethodObj)    // 0 Arguments

    Scope (\_SB.PC00.I2C0.TPAD)
    {
        Name (TCRS, ResourceTemplate ()
        {
            I2cSerialBusV2 (0x0015, ControllerInitiated, 0x00061A80,
                AddressingMode7Bit, "\\_SB.PC00.I2C0",
                0x00, ResourceConsumer, , Exclusive,
                )
            GpioInt (Level, ActiveLow, ExclusiveAndWake, PullUp, 0x0000,
                "\\_SB.GPI0", 0x00, ResourceConsumer, ,
                )
                {   // Pin list
                    0x01C7
                }
        })

        Method (_CRS, 0, Serialized)  // _CRS: Current Resource Settings
        {
            If (_OSI ("Darwin"))
            {
                HID2 = One
                Return (TCRS)
            }
            Else
            {
                Return (\_SB.PC00.I2C0.TPAD.XCRS ())
            }
        }
    }
}
