;查找RSDP
jmp init_ACPI

fake_rsdp:
        loop search_rsdp
NO_RSDP:
        mov eax,0
ret
search_rsdp:       ;专有方法，不保留现场。
    add edi,10h    ;该标志始终16字节对齐
    cmp dword [edi],'RSD '  ;比较当前指向内存是否是RSDP标志
    je found_rsdp
    loop search_rsdp
                
    %if serial_debug = 1
        pushad
        serial_print SDB_NORSDP
        popad
    %endif
        jmp NO_RSDP
            found_rsdp:
                cmp dword [edi+4],'PTR '     ;确认是否是真的RSDP标志
                jne fake_rsdp              ;不是则重新搜索
                pushad
                    ;校验和
                    xor eax,eax
                    mov ecx,20d
                    rsdp_checksum:
                        add al,[edi]
                        inc edi
                    loop rsdp_checksum
                    cmp al,0        ;<━━━━━━┓
                popad               ;       ┃
                jne fake_rsdp     ;依赖cmp al,0，中间不要加别的代码
                mov [ACPI_RSDP_addr],edi     ;保存RSDP地址
                mov eax,[edi+9]
                mov [ACPI_SIGN],eax
                mov ax,[edi+13]
                mov [ACPI_SIGN+4],ax
                %if serial_debug = 1
                    pushad
                    serial_print SDB_AADDR
                    mov eax,[ACPI_RSDP_addr]
                    mov esi,SDB_TEMP
                    call dword_hex
                    serial_print SDB_TEMP
                    serial_print SDB_OEMID
                    serial_print ACPI_SIGN
                    serial_print SDB_NEXT_LINE
                    popad
                %endif
        mov eax,1
ret
    
    
    init_ACPI:
                
                
            xor eax,eax
            mov ax,[40eh]
            cmp ax,0
            je no_EBDA
                shl eax,4
                %if serial_debug = 1
                    pushad
                    serial_print SDB_EBDA
                    mov esi,SDB_TEMP
                    call dword_hex
                    serial_print SDB_TEMP
                    serial_print SDB_SERHEBDA
                    popad
                %endif
                mov edi,eax
                sub edi,10h
                mov ecx,40h
                call search_rsdp
                cmp eax,0
                jne found_acpi
            no_EBDA:
            %if serial_debug = 1
                serial_print SDB_SERHMRSDP
            %endif
            mov edi,0xDFFF0    ;首次自增后为起始地址0E0000h
            mov ecx,2000h      ;搜索范围为0E0000h到0FFFFFh,共20000h字节，由于该标志16字节对齐，每次自增10
            call search_rsdp
            cmp eax,0
            je acpi_not_found
            found_acpi:
                mov esi,ACPI_RSDP_addr
                mov al,[esi+15]
                mov [ACPI_VER],al
                
                %if serial_debug = 1
                    call hex2ascii
                    mov [SDB_ACPIVER],ax
                    serial_print SDB_ACPIV
                %endif
            jmp acpi_finish
            acpi_not_found:
            
            acpi_finish:
                