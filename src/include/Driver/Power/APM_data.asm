section .drv16
APM_Supported:          db      0           ;0:未知,1:支持,0ffh:不支持

section .text32
%if serial_debug = 1
    ;如启用了串口调试的数据
    ;没事别在非0结尾的地方插东西!!!!!!!
    SDB_APM_INIT:   db   "NO ACPI,Fallback APM..." ,0ah,0dh,0
%endif