section .drv16
ACPI_Enabled:       db 0            ;启动后赋值为67h,其它任何值都应认为ACPI无效.
section .text32
shutdown:       dd shutdown_fallback 

shutdown_msg:   db 'CPU-ASM cannot power off your computer automatically,You can safely cut off the power of computer now.' ,0ah,0dh
                db 'You are seeing this screen because CPU-ASM cannot find a power management support function such as ACPI or APM',0ah,0dh
                db 'If you are sure that you have a power management, you can send an issue on GitHub.' ,0ah,0dh
                db 'Or submit feedback to hh1911391294@163.com ',0ah,0dh,0 
%include "Driver\Power\ACPI_data.asm"
%include "Driver\Power\APM_data.asm"  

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
    SDB_RSDT:       db   "Fallback to RSDT,Sign as",0
    SDB_RSDT_OEMID: db   6 dup (0),0ah,0dh,0
    SDB_FADT:       db   "Found FADT,Sign as:"
    SDB_FADT_OEMID: db   6 dup (0),0ah,0dh,0
    SDB_DSDT:       db   "Found DSDT,Sign as:"
    SDB_DSDT_OEMID: db   6 dup (0),0ah,0dh,0
    SDB_FOUND_S5:   db   "S5 Found!!! ACPI Enable!",0ah,0dh,0
    SDB_SDOWN:      db   "Shutting down." ,0ah,0dh,0
%endif