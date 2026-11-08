                ;查找RSDP
                
                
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
            jne acpi_not_found
            found_acpi:
            
            acpi_not_found:
                