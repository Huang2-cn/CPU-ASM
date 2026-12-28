section .drv16
init_APM:
    pushad
    cmp [ACPI_Enabled],byte 67h
    je NO_APM
    %if serial_debug = 1
        pushad
            serial_print SDB_APM_INIT
        popad
    %endif
    pushf
    cli
    push bp
    push ds
    push es
    push gs
    push fs
    push si
    mov bp,sp
    jmp gdt_code_16-gdt_start:get_APM
    get_APM:
    [bits 16]
        mov ax,gdt_data_16-gdt_start
        mov ds,ax
        mov es,ax
        mov fs,ax
        mov gs,ax
        mov ss,ax
        mov eax,cr0         ;临时回16位实模式
        and al,11111110b
        mov cr0,eax
        jmp drv16_seg:gAPM-drv16_start
        gAPM:
            xor eax,eax     
            mov ds,ax
            mov fs,ax
            mov gs,ax
            mov es,ax
            mov ax,drv16_ss
            mov ss,ax
            mov sp,drv16_sp
            lidt [real_mode_idtr]   ;前面保存了实模式的IDT
            xor ebx,ebx
            mov ax,5300h
            int 15h
            jc APM_Fail
            cmp ah,0
            je APM_Fail
            mov ax,5303h
            xor ebx,ebx
            int 15h
            jc APM_Fail
                    
            APM_Finish16:
            mov sp,bp
            lgdt [gdt_reg]
            mov eax,cr0         ;返回32位保护模式
            or eax,1
            mov cr0,eax
            jmp gdt_code-gdt_start:gAPM_return32
            APM_Fail:
                mov [APM_Supported],byte 0ffh           ;不支持
            jmp APM_Finish16
        [bits 32]
        gAPM_return32:
            mov ax,gdt_stack-gdt_start
            mov ss,ax
            lidt [idtr]
        pop si
        pop fs
        pop gs
        pop es
        pop ds
        pop bp
    popf
    NO_APM:
    popad
ret
section .text32