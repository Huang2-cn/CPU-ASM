AMD:                db  "AuthenticAMD",0
AMD_Corp:           db  "AMD",0
Hygon:              db  "HygonGenuine",0   
Hygon_Corp:         db  "Hygon",0
AMD_Family_Table:
    
        dw "0F"                  ;标记
        dd AMD_Family_F_Table ;指向子表

dw 6h


AMD_Family_F_Table:


dw 6h