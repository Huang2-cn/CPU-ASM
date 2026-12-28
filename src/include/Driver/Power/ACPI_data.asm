ACPI_RSDP_addr:     dd  0
ACPI_VER:           db  'N'
ACPI_SIGN:          db  6 dup(0)
                    db 0
ACPI_XSDT_ADDR:     dd 0
ACPI_DSDT_ADDR:     dd 0
ACPI_PM1a_CNT_BLK:  dd 0
ACPI_PM1b_CNT_BLK:  dd 0
ACPI_S5_TYPa:       db 0
ACPI_S5_TYPb:       db 0            ;是否需要依靠ACPI_PM1b_CNT_BLK判断

