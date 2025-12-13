;--------------------------------------------------------------------
; Programme pour travailler avec le clavier et le terminal (entrée-sortie)
; Sous-programmes: 
;   sprint - affichage d'une chaîne (adresse dans EAX)
;   sprintLF - affichage d'une chaîne avec saut de ligne
;   sread - lecture d'une chaîne (adresse du tampon dans ECX, longueur dans EDX)
;   slen - calcul de la longueur d'une chaîne (adresse dans EAX, résultat dans EAX)
;   iprint - affichage d'un nombre entier (valeur dans EAX)
;   iprintLF - affichage d'un nombre entier avec saut de ligne
;   atoi - conversion d'une chaîne en nombre entier (adresse dans EAX, résultat dans EAX)
;   quit - fin du programme
;--------------------------------------------------------------------

;------------------------------------------
; Affichage d'une chaîne
; Entrée:  EAX = adresse de la chaîne
; Sortie: aucune
;------------------------------------------
sprint:
    push    edx
    push    ecx
    push    ebx
    push    eax
    call    slen          ; calcul de la longueur de la chaîne
    
    mov     edx, eax      ; longueur de la chaîne
    pop     eax           ; adresse de la chaîne
    mov     ecx, eax      ; adresse de la chaîne
    mov     ebx, 1        ; stdout
    mov     eax, 4        ; sys_write
    int     80h
    
    pop     ebx
    pop     ecx
    pop     edx
    ret

;------------------------------------------
; Affichage d'une chaîne avec saut de ligne (LF)
; Entrée:  EAX = adresse de la chaîne
; Sortie: aucune
;------------------------------------------
sprintLF:
    call    sprint
    push    eax
    mov     eax, 0Ah      ; caractère LF
    push    eax
    mov     eax, esp      ; adresse du caractère LF dans la pile
    call    sprint
    pop     eax
    pop     eax
    ret

;------------------------------------------
; Lecture d'une chaîne depuis stdin
; Entrée:  ECX = adresse du tampon
;          EDX = taille du tampon
; Sortie:  tampon rempli avec les données entrées
;------------------------------------------
sread:
    push    eax
    push    ebx
    mov     ebx, 0        ; stdin
    mov     eax, 3        ; sys_read
    int     80h
    pop     ebx
    pop     eax
    ret

;------------------------------------------
; Calcul de la longueur d'une chaîne
; Entrée:  EAX = adresse de la chaîne
; Sortie: EAX = longueur de la chaîne
;------------------------------------------
slen:
    push    ebx
    mov     ebx, eax      ; sauvegarde de l'adresse de la chaîne
.nextchar:
    cmp     byte [eax], 0 ; comparaison du caractère avec 0
    jz      .finished     ; si 0, fin
    inc     eax           ; sinon, passage au caractère suivant
    jmp     .nextchar
.finished:
    sub     eax, ebx      ; calcul de la longueur
    pop     ebx
    ret

;------------------------------------------
; Affichage d'un nombre entier
; Entrée:  EAX = nombre entier
; Sortie: aucune
;------------------------------------------
iprint:
    push    eax
    push    ecx
    push    edx
    push    esi
    mov     ecx, 0        ; compteur de chiffres
.divloop:
    inc     ecx
    mov     edx, 0
    mov     esi, 10
    idiv    esi           ; EAX = EAX/10, EDX = reste
    add     edx, 48       ; conversion du chiffre en ASCII
    push    edx           ; sauvegarde dans la pile
    cmp     eax, 0
    jnz     .divloop      ; continue si EAX != 0
.printloop:
    dec     ecx
    mov     eax, esp
    call    sprint
    pop     eax
    cmp     ecx, 0
    jnz     .printloop
    pop     esi
    pop     edx
    pop     ecx
    pop     eax
    ret

;------------------------------------------
; Affichage d'un nombre entier avec saut de ligne
; Entrée:  EAX = nombre entier
; Sortie: aucune
;------------------------------------------
iprintLF:
    call    iprint
    push    eax
    mov     eax, 0Ah
    push    eax
    mov     eax, esp
    call    sprint
    pop     eax
    pop     eax
    ret

;------------------------------------------
; Conversion d'une chaîne en nombre entier (atoi)
; Entrée:  EAX = adresse de la chaîne
; Sortie: EAX = nombre entier
;------------------------------------------
atoi:
    push    ebx
    push    ecx
    push    edx
    push    esi
    mov     esi, eax      ; sauvegarde de l'adresse de la chaîne
    mov     eax, 0        ; initialisation du résultat
    mov     ecx, 0        ; initialisation du compteur
.multiplyLoop:
    xor     ebx, ebx
    mov     bl, [esi+ecx] ; prise du caractère suivant
    cmp     bl, 48        ; comparaison avec '0'
    jl      .finished
    cmp     bl, 57        ; comparaison avec '9'
    jg      .finished
    sub     bl, 48        ; conversion du caractère en chiffre
    add     eax, ebx
    mov     ebx, 10
    mul     ebx           ; EAX = EAX * 10
    inc     ecx
    jmp     .multiplyLoop
.finished:
    mov     ebx, 10
    div     ebx           ; correction de la dernière multiplication
    pop     esi
    pop     edx
    pop     ecx
    pop     ebx
    ret

;------------------------------------------
; Fin du programme
; Entrée:  aucune
; Sortie: aucune
;------------------------------------------
quit:
    mov     ebx, 0        ; code de retour 0
    mov     eax, 1        ; sys_exit
    int     80h
    ret
