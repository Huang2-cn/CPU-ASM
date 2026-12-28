%include "Driver\Power\ACPI.asm"  
%include 'Driver\Power\APM.asm'
shutdown_fallback:
    mov al,09h
    call dword [clean_screen]
    prints 0h,09h,shutdown_msg
    shutdown_halt:
        cli
        hlt
    jmp shutdown_halt