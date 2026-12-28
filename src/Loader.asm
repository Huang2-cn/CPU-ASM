%include "define.asm"
section .text16 vstart=0
global main
[bits 16]
main:
    nop              ;给NTFS磕三个头
    nop              ;第二个
    nop              ;第三个
    mov ax,cs        ;把cs寄存器的值拿出来
    add ax,10        ;加上10
    mov ss,ax        ;再给栈段寄存器
    mov sp,0ffffh    ;初始化栈指针
    call getip
        getip:       ;变相获得ip寄存器的值
            pop di   ;放到di里(作为全局偏移量保证兼容性)
            mov ax,$-main    ;减去getip之前的机器码长度    
            inc di
            sub di,ax
    mov ax,cs
    mov ds,ax           ;初始化数据段寄存器
    push di
    xor eax,eax
    mov ax,cs
    shl eax,4
    movzx edx,di
    add eax,edx
    add eax,entered_32
    mov [far_eip+di],eax
    pop di
    MOV AH,00h
    MOV AL,03h          ; 80x25 16色文本模式
    INT 10H
    mov ax,0b800h
    mov es,ax
    mov si,0
    mov bx,ld_information
    mov cl,10001010b
    call pstr_16
    ;加载32位代码过程 
    cli         ;屏蔽外部中断
    mov bx,di
    mov ax,100h
    mov es,ax
    mov si,DESCRIBE_TAB_ORG        
    add si,bx
    xor edi,edi
    mov ecx,(DESCRIBE_TABLE_END-DESCRIBE_TABLE)/4
    move_table:
        mov eax,[si]
        add si,4
        stosd
    a32 loop move_table
    mov ax,0
    mov ds,ax
    xor eax,eax
    mov ax,cs
    shl eax,4
    movzx edx,bx
    add eax,edx
    mov [LOAD_BASE],eax
    lgdt [gdt_reg]
    mov eax,cr0
    or eax,1                                ;设置PE位
    mov cr0,eax
;跳转到32位代码并设置cs段选择子
DB 66h,0EAh
far_eip:    dd 0
            dw gdt_code-gdt_start
            
pstr_16:
    add bx,di
    pstr16_loop:
        mov al,ds:[bx]
        cmp al,0
        jne pstr16_next
            ret
        pstr16_next:
        call pchar16
        inc bx
    jmp pstr16_loop
    pchar16:
        mov es:[si],al
        inc si
        mov es:[si],cl
        inc si
ret
            
            ;以下是32位部分 
[bits 32]
    entered_32:
        mov ax,gdt_data-gdt_start
        mov es,ax
        mov ds,ax
        mov esi,DESCRIBE_TAB_ORG+DESCRIBE_TABLE_END-DESCRIBE_TABLE
        add esi,[LOAD_BASE]
        mov edi,drv16_liner
        mov ecx,(drv16_end-drv16_start+3)/4    
    move_16drv:
        mov eax,[esi]
        add esi,4
        stosd
    loop move_16drv
        mov esi,DESCRIBE_TAB_ORG+DESCRIBE_TABLE_END-DESCRIBE_TABLE+drv16_end-drv16_start
        add esi,[LOAD_BASE]
        mov edi,Protect_liner
        mov ecx,(text32_end-main_32+3)/4
    move_code:
        mov eax,[esi]
        add esi,4
        stosd
    loop move_code
    jmp gdt_code-gdt_start:Protect_liner
            
ld_information: db 'Boot Succeed,Loading 32-Bit mode.' ,0

;加载器代码与数据部分结束     
DESCRIBE_TAB_ORG:
%include "discribe_table.asm"
section .drv16 vstart=drv16_liner align=1
drv16_start:
;先声明占位
%include "..\Main.asm"

section .text32
text32_end:
db 'ENDC'
;以下都将是待分配的内存空间，不需要加载,由程序进行初始化
%include 'EMPTY_DATA.asm'
section .drv16
drv16_end: