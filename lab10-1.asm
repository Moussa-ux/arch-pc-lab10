;---
; Écriture dans un fichier d'une chaîne entrée sur demande
;---
%include 'in_out.asm'

SECTION .data
filename db 'readme.txt', 0h    ; Nom du fichier
msg db 'Введите строку для записи в файл: ', 0h   ; Message

SECTION .bss
contents resb 255    ; variable pour la chaîne entrée

SECTION .text
   global _start
_start:

; --- Affichage du message `msg`
   mov eax,msg
   call sprint

; --- Écriture de la chaîne entrée au clavier dans `contents`
   mov ecx, contents
   mov edx, 255
   call sread

; --- Ouverture du fichier existant (`sys_open`)
   mov ecx, 2    ; ouverture en écriture (2)
   mov ebx, filename
   mov eax, 5
   int 80h

; --- Écriture du descripteur de fichier dans `esi`
   mov esi, eax

; --- Calcul de la longueur de la chaîne entrée
   mov eax, contents   ; dans `eax` sera écrit le nombre
   call slen    ; de bytes entrés

; --- Écriture dans le fichier `contents` (`sys_write`)
   mov edx, eax
   mov ecx, contents
   mov ebx, esi
   mov eax, 4
   int 80h

; --- Fermeture du fichier (`sys_close`)
   mov ebx, esi
   mov eax, 6
   int 80h

   call quit
