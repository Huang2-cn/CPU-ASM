;查找RSDP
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
        pushad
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
            pushad
                serial_print SDB_SERHMRSDP
            popad
            %endif
            mov edi,0xDFFF0    ;首次自增后为起始地址0E0000h
            mov ecx,2000h      ;搜索范围为0E0000h到0FFFFFh,共20000h字节，由于该标志16字节对齐，每次自增10
            call search_rsdp
            cmp eax,0
            je acpi_not_found
            found_acpi:
                mov esi,[ACPI_RSDP_addr]
                mov al,[esi+15]
                mov [ACPI_VER],al
                
                %if serial_debug = 1
                pushad
                    call hex2ascii
                    mov [SDB_ACPIVER],ax
                    serial_print SDB_ACPIV
                popad
                %endif
                cmp al,2            ;看ACPI版本大于2吗
                jnae use_rsdt
                ;尝试xsdt
                    mov ecx,[esi+20]        ;长度
                    cmp ecx,2048
                    ja use_rsdt
                    cmp ecx,36
                    jnae use_rsdt           ;就你小子让我ecx跑了0ffffffffh次？
                    mov edi,esi
                    xor al,al
                    ext_rsdp_checksum:
                        add al,[edi]
                        inc edi
                    loop ext_rsdp_checksum
                    cmp al,0
                    jne use_rsdt
                    mov eax,[esi+28]
                    cmp eax,0                ;超了32位寻址！
                    jne use_rsdt
                    mov esi,[esi+24]
                    mov [ACPI_XSDT_ADDR],esi
                    mov eax,[esi]           
                    cmp eax,'XSDT'
                    jne use_rsdt             ;无有效签名
                    mov ecx,[esi+4]          ;长度
                    cmp ecx,2048
                    ja use_rsdt
                    cmp ecx,44               ;xsdt不会小于44Byte
                    jnae use_rsdt           
                    mov edi,esi
                    xor al,al
                    xsdt_checksum:
                        add al,[edi]
                        inc edi
                    loop xsdt_checksum
                    cmp al,0
                    jne use_rsdt
                    %if serial_debug = 1
                    pushad
                        mov eax,[esi+0ah]
                        mov [SDB_XSDT_OEMID],eax
                        mov ax,[esi+0eh]
                        mov [SDB_XSDT_OEMID+4],ax
                        serial_print SDB_XSDT
                    popad
                    %endif
                    
                    mov eax,[esi+28h]
                    cmp eax,0           
                    jne use_rsdt        ;超寻址范围
                    mov esi,[esi+24h]
                    call process_FADT
                    jmp acpi_finish
                use_rsdt:
                    mov esi,[ACPI_RSDP_addr]
                
                    jmp acpi_finish
                acpi_not_found:
                
                    jmp acpi_finish
                process_FADT:           ;esi=FADT地址，成功返回0，结果会写入数据段
                pushad
                    cmp [esi],Dword 'FACP'
                    jne p_FADT_err          ;签名不合法
                    mov ecx,[esi+4]
                    cmp ecx,74h
                    jnae p_FADT_err
                    cmp ecx,2048
                    jae p_FADT_err          ;长度不合法
                    mov edi,esi
                    xor al,al
                    FADT_checksum:
                        add al,[edi]
                        inc edi
                    loop FADT_checksum
                    cmp al,0
                    jne p_FADT_err
                    %if serial_debug = 1
                    pushad
                        mov eax,[esi+0ah]
                        mov [SDB_FADT_OEMID],eax
                        mov ax,[esi+0eh]
                        mov [SDB_FADT_OEMID+4],ax
                        serial_print SDB_FADT
                    popad
                    %endif
                    mov al,[esi+59h]
                    cmp al,2
                    jnae p_FADT_err     ;如果寄存器长度小于2就有问题
                    mov eax,[esi+40h]
                    mov [ACPI_PM1a_CNT_BLK],eax
                    mov eax,[esi+44h]
                    mov [ACPI_PM1b_CNT_BLK],eax
                    mov eax,[esi+8ch+4]
                    cmp eax,0
                    jne X_DSDT_Unusable
                    mov eax,[esi+8ch]
                    cmp eax,400h        ;你总不能在IVT里吧
                    jnae Process_DSDT
                    X_DSDT_Unusable:
                    mov eax,[esi+28h]
                    ;解析DSDT
                    Process_DSDT:
                    mov esi,eax
                    cmp [esi],dword 'DSDT'
                    jne p_FADT_err
                    mov ecx,[esi+4]
                    cmp ecx,2Ah         ;找S5的前提是有S5，所以纯24的表虽然合法也不要
                    jnae p_FADT_err
                    cmp ecx,2*1024*1024 ;2MB
                    ja p_FADT_err
                    mov edi,esi
                    xor al,al
                    DSDT_checksum:
                        add al,[edi]
                        inc edi
                    loop DSDT_checksum
                    cmp al,0
                    jne p_FADT_err
                    
                    %if serial_debug = 1
                    pushad
                        mov eax,[esi+0ah]
                        mov [SDB_DSDT_OEMID],eax
                        mov ax,[esi+0eh]
                        mov [SDB_DSDT_OEMID+4],ax
                        serial_print SDB_DSDT
                    popad
                    %endif
                    mov ecx,[esi+4]
                    sub ecx,27h
                    mov edi,esi
                    add edi,24h
                    ACPI_Search_S5:
                        cmp [edi],dword 5F35535Fh
                        jne ASS5_next           ;不优雅的缩写
                        cmp [edi-1],byte 08h
                        je ASS5_found
                        cmp [edi-2],word 5C08h
                        je ASS5_found
                    ASS5_next:
                        ;没找到
                    inc edi
                    loop ACPI_Search_S5
                        jmp p_FADT_err
                    ASS5_found:
                    ;找到了
                    call ACPI_DECODE_S
                    mov [ACPI_S5_TYPa],al
                    mov [ACPI_S5_TYPb],ah
                    mov [ACPI_Enabled],byte 67h
                    
                    %if serial_debug = 1
                        pushad
                            serial_print SDB_FOUND_S5
                        popad
                    %endif
                popad
                mov eax,0
                ret
                p_FADT_err:
                popad
                mov eax,1
                ret
                acpi_finish:
                popad
            ret
            ACPI_DECODE_S:     ;传入：edi=S地址，无论是S几,返回al=a，ah=b(不存在为垃圾值,失败为5,完全失败eax=-1,否则eax高位为0)
                push ebx
                push edi
                xor eax,eax
                    mov bl,[edi+5h]
                    shr bl,6
                    inc bl
                    movzx ebx,bl
                    mov al,[edi+ebx+5h]
                    cmp al,02h
                    jnae ACPI_DS_Fail
                    mov al,[edi+ebx+6h]
                    cmp al,0Ah
                    jne ACPI_DS_Verify_a
                        mov al,[edi+ebx+7h]
                        inc ebx
                    ACPI_DS_Verify_a:
                        cmp al,7
                        ja ACPI_DS_Fail         ;TYPa都坏了那还玩个脑袋
                    mov ah,[edi+ebx+07h]
                    cmp ah,0Ah
                    jne ACPI_DS_Verify_b
                        mov ah,[edi+ebx+08h]
                    ACPI_DS_Verify_b:
                        cmp ah,7
                        jna ACPI_DS_Suc
                            mov ah,5
                    jmp ACPI_DS_Suc
                ACPI_DS_Fail:
                    mov eax,-1
                ACPI_DS_Suc:
                pop edi
                pop ebx
            ret
            
            
            
            shutdown_ACPI:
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
                je shutdown_fallback
                movzx eax,byte [ACPI_S5_TYPb]
                shl eax,10
                or eax,2000h 
                out dx,ax
                jmp shutdown_fallback