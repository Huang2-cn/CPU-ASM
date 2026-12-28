VIA_CPU:              ;当检测到CPU是VIA时
copystr Vendor_name,VIA_Corp
jmp Calc_VIA_Family
Zhaoxin_CPU:
copystr Vendor_name,Zhaoxin_Corp
jmp Calc_VIA_Family
ZIT_CPU:
copystr Vendor_name,ZIT_Corp
jmp Calc_VIA_Family

;你可以是Cyrix和IDT,也可以是VIA,亦或是兆芯,
;甚至可以是IBM和Texas Instruments,
;也许是意法半导体?
;没人知道你真正是谁.
;2026/12/21:我或许还是应该把这些玩意分开来算
;2026/12/21下午:似乎分不开兆芯和VIA,随他去吧
;2026/12/20:等待公式来补齐...

Calc_VIA_Family:


jmp Corp_Process_fin