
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


%if serial_debug = 1
    ;如启用了串口调试的数据
    ;没事别在非0结尾的地方插东西!!!!!!!
    SDB_EBDA:       db   "FOUND EBDA AT:",0
    SDB_SERHEBDA:   db   "Searching RSDP in EBDA..." ,0
    SDB_NORSDP:     db   "RSDP NOT FOUND THERE." ,0ah,0dh,0
    SDB_SERHMRSDP:  db   "Searching RSDP in High Mem..." ,0
    SDB_AADDR:      db   "RSDP Found in:",0
    SDB_OEMID:      db   "ACPI OEMID IS:",0
    SDB_ACPIV:      db   "ACPI Ver."
    SDB_ACPIVER:    db   0,0,0ah,0dh,0
    SDB_XSDT:       db   "Found XSDT,Sign as:"
    SDB_XSDT_OEMID: db   6 dup (0),0ah,0dh,0
    SDB_FADT:       db   "Found FADT,Sign as:"
    SDB_FADT_OEMID: db   6 dup (0),0ah,0dh,0
    SDB_DSDT:       db   "Found DSDT,Sign as:"
    SDB_DSDT_OEMID: db   6 dup (0),0ah,0dh,0
    SDB_FOUND_S5:   db   "S5 Found!!! ACPI Enable!",0ah,0dh,0
    SDB_SDOWN:      db   "Shutting down." ,0ah,0dh,0
%endif