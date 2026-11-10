section .text
stopped_msg:        db  "Halted.", 0ah,0dh,0
GP_MSG:             db  "ERROR: Interrupt #GP OCCURED!",0ah,0dh,0
UD_MSG:             db  "ERROR: Interrupt #UD OCCURED!",0ah,0dh,0
DF_MSG:             db  "ERROR: Interrupt #DF OCCURED!",0ah,0dh,0
ER_MSG:             db  "CPU-ASM cannot continue,please contact developer in hh1911391294@163.com or submit issue on Github.", 0ah, 0dh
                    db  "And provide the following message:", 0ah,0dh
                    db  "CS Register:0x"
ER_CS:              db  "?","?","?","?",0ah,0dh
                    db  "EIP Register:0x"
ER_EIP:             db  "?","?","?","?","?","?","?","?",0ah,0dh
                    db  0
                    
                    
ACPI_RSDP_addr:     dd  0
ACPI_VER:           db  'N'
ACPI_SIGN:          db  6 dup(0)
                    db 0
                       
Clock_INFO:         db  0,"Clock infomation",0ah,0dh,0                    

                    
   
CPU_Freq_Info:      db  'Frequency: ',0
Freq:               db  'NaN',0,0,0
MHz:                db  'MHz.       ',0
Multiplier_Info:    db  'Multiplier: '
Multiplier:         db  'NaN',0,0,0
BCLK_Info:          db  'Bus Clock: ',0
BCLK:               db  'NaN',0,0,0,0
Support_TSC:        db  1
Support_MSR:        db  1
Reading_MSR:        db  0
                    
                    
                    
Intel:              db  "GenuineIntel",0   
Intel_Corp:         db  "Intel",0
AMD:                db  "AuthenticAMD",0   
AMD_Corp:           db  "AMD",0



CPU_Freq:           dw  0  
Multi_Freq:         db  0
BUS_Freq:           dw  0

   
%include "Driver\Video\Video_data.asm"         
%include "Intel_data.asm"
%include "AMD_data.asm"
%if serial_debug = 1
    ;如启用了串口调试的数据
    ;没事别在非0结尾的地方插东西!!!!!!!
    SDB_INFO:       db   "-====CPU-ASM DEBUG INFOMATION====-",0ah,0dh
                    db   "Serial Port DEBUG is Enabled.", 0ah,0dh,0
    SDB_VADDR:      db   "Video address Base:"
    SDB_TEMP:       db   8 dup (0),0ah,0dh,0
    SDB_EBDA:       db   "FOUND EBDA AT:",0
    SDB_SERHEBDA:   db   "Searching RSDP in EBDA..." ,0
    SDB_NORSDP:     db   "RSDP NOT FOUND THERE." ,0ah,0dh,0
    SDB_SERHMRSDP:  db   "Searching RSDP in High Mem..." ,0
    SDB_AADDR:      db   "RSDP Found in:",0
    SDB_OEMID:      db   "ACPI OEMID IS:",0
    SDB_ACPIV:      db   "ACPI Ver."
    SDB_ACPIVER:    db   0,0,0
    SDB_UD:         db   "#UD",0
    SDB_GP:         db   "#GP",0
    SDB_DF:         db   "#DF",0
    SDB_KEYBORAD:   db   "KEYBORAD",0
    SDB_SERIAL:     db   "SERIAL",0
    SDB_LPT:        db   "LPT",0
    SDB_TMR:        db   "TIMER",0
    SDB_FLOPPY:     db   "FLOPPY",0
    SDB_UNKNOWN:    db   "UNKNOWN",0
    SDB_TEST:       db   "TEST",0
    SDB_MOUSE:      db   "MOUSE",0
    SDB_INT:        db   "Interrupt ",0
    SDB_OCC:        db   " Occurred.", 0ah,0dh,0
    SDB_EAX:        db   "EAX: "
    SDB_EAX_VALUE:  db   8 dup(0),0ah,0dh
    SDB_EBX:        db   "EBX: "
    SDB_EBX_VALUE:  db   8 dup(0),0ah,0dh
    SDB_ECX:        db   "ECX: "
    SDB_ECX_VALUE:  db   8 dup(0),0ah,0dh
    SDB_EDX:        db   "EDX: "
    SDB_EDX_VALUE:  db   8 dup(0),0ah,0dh,0
    SDB_16BPP:      db   "In 16 BPP Video Mode!",0ah,0dh,0
    SDB_800_256C:   db   "In 800*600 256 Colors Video Mode!",0ah,0dh
                    db   "Found VBE Protected Mode Interface in:",0
    SDB_1024_256C:  db   "In 1024*768 256 Colors Video Mode!",0ah,0dh,0
    DIV0:           db   "DIV 0!!!",0ah,0dh,0
    SDB_REF_DESK:   db   "Refresh Desktop." ,0ah,0dh,0
    SDB_REF_WIN:    db   "Refresh window at:"
    SDB_WIN_POS:    db   8 dup(0),0ah,0dh,0
    SDB_MOUSE_OK:   db   "Mouse initialization "
    SDB_SUC:        db   "Succeed." ,0ah,0dh,0
    SDB_FAIL:       db   "Fail."            
    SDB_NEXT_LINE:  db   0ah,0dh,0
%endif
            