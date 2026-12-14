section .text
global main_32
%include "define.asm"
[org 1000h]
main_32:
    [bits 16]
    enter_32:
        cli
        
        mov ax,90h 
        mov es,ax
        mov ax,0
        mov ds,ax
        mov [BOOTDISK],dl
        lgdt [gdt_reg]
        mov eax,cr0
        or eax,1                                ;设置PE位
        mov cr0,eax
        jmp gdt_code-gdt_start:entered_32       ;跳转到32位代码并设置cs段选择子
        ;以下是32位部分 
        [bits 32]
        %include "32_sub.asm"   ;常规子程序  
    entered_32:   
            mov ax,gdt_stack-gdt_start
            mov ss,ax
            mov ax,gdt_data-gdt_start
            mov ds,ax
            mov es,ax
            mov fs,ax
            mov gs,ax
            mov esp,4000h      
            ;现在起,可以使用栈了
            xor ebx,ebx
            xor eax,eax
            xor ecx,ecx
            xor edx,edx
            xor esi,esi
            xor edi,edi
            ;即将分配内存的初始化为0
            mov esi,EMPTY_MEM
                initialize_MEM:
                    mov [esi],DWORD 0
                    cmp esi,EMPTY_MEM_END
                    jae initialize_MEM_Finished
                    add esi,4
                    jmp initialize_MEM
                initialize_MEM_Finished:
                mov [MEM_AVAILABLE],DWORD EMPTY_MEM_END         ;初始化可自由分配的内存位置
            ;启用串口
            mov dx,serial_port+3
                                ;LCR寄存器
            mov al,80h          ;最高位置1，波特率
            out dx,al
            
            mov dx,serial_port  ;波特率分频器低8位
            mov al,0ch          ;波特率9600
            out dx,al
            
            mov dx,serial_port+1
                                ;低八位
            xor al,al
            out dx,al
            ;波特率分频器值=1843200/(目标波特率*16)
            
            mov dx,serial_port+3
                                ;八位,无校验位，1终止位
            mov al,11b
            out dx,al
            
            mov dx,serial_port+2
                                ;FIFO控制
            mov al,0C7h
            out dx,al
            
            mov dx,serial_port+4
                                ;DTR,RTS
            mov al,1011b
            out dx,al
                %if serial_debug = 1
                    serial_print SDB_INFO
                    serial_print compile_info
                    serial_print SDB_NEXT_LINE
                %endif
            xor bl,bl
            mov al,00110110b    ;通道0, 读写高低字节, 模式3(方波), 二进制
            out 43h,al          ;发送控制字到 PIT 控制端口
            mov ax,59255        ;分频值
            out 40h,al          ;发送低字节
            mov al,ah
            out 40h,al          ;发送高字节
            mov al,0ADh         ;暂时禁用键盘
            out 64h,al
            mouse_resend:       ;重发跳转到这
            inc bl
            cmp bl,4                    ;若失败3次
            jae mouse_fail               ;放弃
            call test_keyboard
            mov al,60h
            out 64h,al          ;表示接下来会发送一个数据字节
            call test_keyboard
            mov al,47h
            out 60h,al          ;启用鼠标
            call test_keyboard
            mov al,0d4h
            out 64h,al          ;告知下一个字节应发送到鼠标
            call test_keyboard
            mov al,0f4h
            out 60h,al          ;激活鼠标电路
            test_mouse:
                inc bl
                in al,64h
                test al,1b
                je test_mouse
                in al,60h
                cmp al,0fah
                je mouse_ack
                cmp al,0feh
                je mouse_resend
                jmp mouse_resend             ;要求重发
            mouse_ack:                
            
            %if serial_debug = 1
                serial_print SDB_MOUSE_OK
            %endif
            mouse_fail:
            mov al,0AEh
            out 64h,al              ;恢复键盘
            %include "set_8259.asm"
                call load_driver_1024_256
                    cmp eax,1           ;判断设定是否成功
                jne FINISH_LOAD_Video_DRIVER
                call load_driver_16BPP
                    cmp eax,1
                jne FINISH_LOAD_Video_DRIVER
                call load_driver_800_256
                    cmp eax,1
                jne skip_video
            FINISH_LOAD_Video_DRIVER:
                %if serial_debug = 1
                    pushad
                        mov eax,[video_base_addr]
                        mov esi,SDB_TEMP
                        call dword_hex
                        serial_print SDB_VADDR
                    popad
                %endif
            call Win_Initialize ;初始化窗口管理系统
            skip_video:
            call init_ACPI      ;初始化ACPI
            sti                 ;启用中断
            %include "set_cpu.asm"
        endian:
            xor eax,eax
            mov [print_X],eax
            mov [print_Y],eax
            prints 0ffh,0fh,stopped_msg
        stop:
            hlt
        jmp stop
        

;中断处理程序==========================================================
%include "interrupt.asm"
section .data
;数据部分=============================================================================
%include "palette_data.asm"  ;調色板初始化用的數據
%include "32_data.asm"
;字模====================================================
chars:
;ASCII字模
%include "ASCII.asm"
;各种描述符
%include "discribe_table.asm"
%include "compile_info.asm"
align 4
DB 'ENDC'               ;结束标志，用于16位加载器
;以下都将是待分配的内存空间，不需要加载,由程序进行初始化
%include 'EMPTY_DATA.asm'