
            shutdown:
                ;关机就不要保存现场了
                cli
                movzx eax,byte [ACPI_S5_TYPa]
                shl eax,10
                or eax,2000h 
                
                %if serial_debug = 1
                    pushad
                        serial_print SDB_SDOWN
                    popad
                %endif
                mov edx,[ACPI_PM1a_CNT_BLK]
                out dx,ax
                mov edx,[ACPI_PM1b_CNT_BLK]
                cmp edx,0
                je endian
                movzx eax,byte [ACPI_S5_TYPb]
                shl eax,10
                or eax,2000h 
                out dx,ax
                jmp endian