section .text
%include "32_video.asm"     ;视频操作子程序
%include "display_CPU.asm"
%include "CPU_Intel.asm"
%include "CPU_AMD.asm"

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
                dec ecx
                cmp dword [edi+4],'PTR '     ;确认是否是真的RSDP标志
                jne search_rsdp              ;不是则重新搜索
                pushad
                    ;校验和
                    xor eax,eax
                    mov ecx,20d
                    rsdp_checksum:
                        add al,[edi]
                        inc edi
                    loop rsdp_checksum
                    cmp al,0        ;←━━━━━━┓
                popad               ;       ┃
                jne search_rsdp     ;依赖cmp al,0，中间不要加别的代码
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
        NO_RSDP:
        mov eax,0
    ret
    serial_out:                 ;串口输出字符串,esi指向字符串
        push dx
        push ax
        push esi
        mov al,[esi]
        SO_LOOP:
            mov dx,serial_port
            out dx,al           ;将AL放入缓冲区
            inc esi
            mov dx,serial_port+5
                test_serial_buffer: 
                                ;测试缓冲区是否已空
                    in al,dx    ;确认数据线是否空闲
                    test al,20h ;确定是否已空
                jz test_serial_buffer
                cmp al,0
            mov al,[esi]
            cmp al,0
        jne SO_LOOP
        pop esi
        pop ax
        pop dx
    ret
        
    hex2ascii:                  ;由直接的16进制值转为对应的ASCII(AL输入,AX输出)
        push bx
            mov bl,al
            and bl,00001111b
            add bl,30h
            cmp bl,3ah
            jnae h2a_low_below_a
                add bl,7
            h2a_low_below_a:
            mov ah,bl
            mov bl,al
            shr bl,4h
            add bl,30h
            cmp bl,3ah
            jnae h2a_high_below_a
                add bl,7
            h2a_high_below_a:
            mov al,bl
        pop bx
    ret
    
    hex2dec:            ;AX为hex值，esi指向输出位置(需要6字节)
        push edx
        push eax
        push ebx
        push edi
        mov edi,esi
        mov bx,0ah      ;10
            h2d:
                xor edx,edx
                div bx
                add dx,'0'
                mov [esi],dx
                inc esi
                cmp ax,0
            jne h2d
            dec esi
            h2d_reverse:
                mov ah,[esi]
                mov al,[edi]
                mov [edi],ah
                mov [esi],al
                mov eax,esi
                sub eax,edi
                inc edi
                dec esi
                cmp eax,1
            ja h2d_reverse
        pop edi
        pop ebx
        pop eax
        pop edx
    ret
    

        dword_hex:       ;16进制数转ASCII函数，数字存储于eax寄存器，esi指向目的内存(1QWORD)
                         ;累了，不想写循环了，虽然能让代码短很多，但是太累了，而且寄存器也不够，push来pop去的，很乱
                push ebx
                mov ebx,eax             ;使用ebx暂存
                shr ebx,1ch             ;移位1c位，拿到最高4位
                call ph_process         
                mov ebx,eax
                shr ebx,18h             ;移位18位，拿到24~28位
                call ph_process
                mov ebx,eax
                shr ebx,14h             ;同理
                call ph_process
                mov ebx,eax
                shr ebx,10h             
                call ph_process
                mov ebx,eax
                shr ebx,0ch
                call ph_process
                mov ebx,eax
                shr ebx,8h
                call ph_process
                mov ebx,eax
                shr ebx,4h
                call ph_process
                mov ebx,eax
                call ph_process
            ph_ret:
                pop ebx
       ret

            ph_process:
                and bl,00001111b        ;清除高4位
                add bl,30h              ;计算ascii
                cmp bl,3ah              ;确定是否需要输出字母
                jnae ph_p               ;jb命令实在是有辱斯文
                    add bl,7
                ph_p:                   ;以此缅怀世界上最好的语言（bushi
                    mov [esi],bl
                    inc esi
            ret


        test_keyboard:          ;确定键盘是否可接受数据，会循环到可接受数据时返回
        push ax
            test_keyboard_loop:
            in al,64h
            and al,10b
            cmp al,0                    ;ibf
            jne test_keyboard_loop
                pop ax
        ret
        
        ;========================================================
        
        delay:                  ;延迟,ecx传入(单位50ms)
            pushad
            delay_loop:
                cmp ecx,0
        je delay_fin
                mov al,00110000b    ;方式0
                out 43h,al
                nop
                mov ax,59255d        ;50ms(
                out 40h,al
                mov al,ah
                nop
                out 40h,al
                delay_ms:
                    mov al,0e2h
                    out 43h,al
                    nop
                    in al,40h
                    test al,10000000b       ;测试OUT引脚
                jz delay_ms
                    dec ecx
            jmp delay_loop
            
        delay_fin:
        popad
        ret                     
        
        refresh_freq:
        pushad
        mov al,[Support_TSC]
        cmp al,0
        je unsupport_func
            rdtsc
            push edx
            push eax
            mov ecx,20d
            call delay
            xor eax,eax
            cpuid
            rdtsc
            mov ebx,1000000d
            div ebx    ;除以1000000得MHZ
            mov ecx,eax;暂存
            pop eax
            pop edx
            mov ebx,1000000d
            div ebx
            sub ecx,eax;得到最终值

            mov [CPU_Freq],cx
            mov ax,cx   ;我不认为CPU会超过65GHz
            mov esi,Freq
            call hex2dec
            mov eax,[print_X]
            push eax
            mov eax,[print_Y]
            push eax
            mov eax,[Freq_X]
            mov [print_X],eax
            mov eax,[Freq_Y]
            mov [print_Y],eax
            prints 0,0FFh,Freq
            prints 0,0FFh,MHz
            
        mov al,[Support_MSR]
        cmp al,0
        je unsupport_func
            xor edx,edx
            xor eax,eax
            xor bh,bh
            xor dx,dx
            mov ax,[CPU_Freq]
            mov bl,[Multi_Freq]
            div bx
            mov [BUS_Freq],ax
            mov esi,BCLK
            call hex2dec
            mov eax,[BCLK_X]
            mov [print_X],eax
            mov eax,[BCLK_Y]
            mov [print_Y],eax
            prints 0,0FFh,BCLK
            prints 0,0FFh,MHz
            
            
        unsupport_func:
            pop eax
            mov [print_Y],eax
            pop eax
            mov [print_X],eax
        popad
        ret
        
   play:                    ;启动蜂鸣器
        push ax             ;保存现场
        in al,61h           ;从61号端口拿来数据
        or al,0011b         ;PB0和PB1置1，启动蜂鸣器和定时器
        out 61h,al
        pop ax              ;还原现场
   ret                     ;返回
   stop_play:                    ;关闭蜂鸣器
        push ax             ;保存现场
        in al,61h           ;从61号端口拿来数据
        and al,0fch         ;调整蜂鸣器计时器控制位
        out 61h,al          ;丢回去
        pop ax              ;还原现场
   ret
   
   request_mem:             ;请求内存,调用时EAX=大小,返回EAX=地址   
   push ebx
   push ecx
        mov ebx,[MEM_AVAILABLE]
        mov ecx,eax
        rqst_mem_clean:
            mov [ebx+ecx-1],byte 0                ;清零
        loop rqst_mem_clean
        add eax,ebx
        mov [MEM_AVAILABLE],eax
        mov eax,ebx
   pop ecx
   pop ebx
   ret