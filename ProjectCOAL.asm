


org 100h

#make_COM#
org 100h

jmp start

; -------- DATA SECTION --------

menu db 13,10,'===== NUMBER SYSTEM CONVERTER =====',13,10
     db '1. Binary to Other Systems',13,10
     db '2. Decimal to Other Systems',13,10
     db '3. Octal to Other Systems',13,10
     db '4. Hexadecimal to Other Systems',13,10
     db '5. Exit',13,10
     db 'Enter your choice: $'

prompt db 13,10,'Enter number: $'
invalid db 13,10,'Invalid input! Try again.',13,10,'$'
result db 13,10,'===== CONVERSION RESULTS =====',13,10,'$'

binMsg db 13,10,'Binary      : $'
octMsg db 13,10,'Octal       : $'
decMsg db 13,10,'Decimal     : $'
hexMsg db 13,10,'Hexadecimal : $'

newline db 13,10,'$'

baseVal dw 10
numVal dw 0
digitCount dw 0
outbuf db 20 dup(0)

; -------- MAIN PROGRAM --------

start:
    mov ax, cs
    mov ds, ax

main_menu:
    lea dx, menu
    mov ah, 09h
    int 21h

    mov ah, 01h
    int 21h

    cmp al, '1'
    je binary_choice

    cmp al, '2'
    je decimal_choice

    cmp al, '3'
    je octal_choice

    cmp al, '4'
    je hex_choice

    cmp al, '5'
    je exit_program

    jmp main_menu

; -------- SELECT SOURCE BASE --------

binary_choice:
    mov word ptr [baseVal], 2
    jmp get_input

decimal_choice:
    mov word ptr [baseVal], 10
    jmp get_input

octal_choice:
    mov word ptr [baseVal], 8
    jmp get_input

hex_choice:
    mov word ptr [baseVal], 16
    jmp get_input

; -------- INPUT NUMBER --------

get_input:
    lea dx, prompt
    mov ah, 09h
    int 21h

    call read_number

    jc invalid_input

    mov [numVal], ax

    lea dx, result
    mov ah, 09h
    int 21h

; -------- BINARY OUTPUT --------

    lea dx, binMsg
    mov ah, 09h
    int 21h

    mov ax, [numVal]
    mov bx, 2
    call print_base

; -------- OCTAL OUTPUT --------

    lea dx, octMsg
    mov ah, 09h
    int 21h

    mov ax, [numVal]
    mov bx, 8
    call print_base

; -------- DECIMAL OUTPUT --------

    lea dx, decMsg
    mov ah, 09h
    int 21h

    mov ax, [numVal]
    mov bx, 10
    call print_base

; -------- HEXADECIMAL OUTPUT --------

    lea dx, hexMsg
    mov ah, 09h
    int 21h

    mov ax, [numVal]
    mov bx, 16
    call print_base

    lea dx, newline
    mov ah, 09h
    int 21h

    jmp main_menu

; -------- READ AND VALIDATE INPUT --------

read_number:
    xor ax, ax
    mov word ptr [digitCount], 0

read_loop:
    mov ah, 01h
    int 21h

    cmp al, 13
    je input_finished

    ; Convert ASCII to digit

    cmp al, '0'
    jb input_error

    cmp al, '9'
    jbe digit_numeric

    cmp al, 'A'
    jb check_lowercase

    cmp al, 'F'
    jbe digit_uppercase

check_lowercase:
    cmp al, 'a'
    jb input_error

    cmp al, 'f'
    ja input_error

    sub al, 'a'
    add al, 10
    jmp digit_ready

digit_uppercase:
    sub al, 'A'
    add al, 10
    jmp digit_ready

digit_numeric:
    sub al, '0'

digit_ready:
    xor cx, cx
    mov cl, al

    ; Check digit is valid for selected base

    cmp cx, [baseVal]
    jae input_error

    ; Calculate: AX = AX * base + digit

    mov bx, [baseVal]
    mul bx

    ; Check overflow

    cmp dx, 0
    jne input_error

    add ax, cx
    jc input_error

    inc word ptr [digitCount]

    jmp read_loop

input_finished:
    cmp word ptr [digitCount], 0
    je input_error

    clc
    ret

input_error:
    stc
    ret

; -------- CONVERSION AND PRINT ROUTINE --------

print_base:
    mov di, offset outbuf

    cmp ax, 0
    jne convert_loop

    mov byte ptr [di], '0'
    jmp print_digits

convert_loop:
    xor dx, dx
    div bx

    ; Convert remainder to ASCII

    cmp dl, 9
    jbe normal_digit

    add dl, 55
    jmp save_digit

normal_digit:
    add dl, '0'

save_digit:
    mov [di], dl
    inc di

    cmp ax, 0
    jne convert_loop

print_digits:
    dec di

print_loop:
    mov dl, [di]
    mov ah, 02h
    int 21h

    cmp di, offset outbuf
    je print_done

    dec di
    jmp print_loop

print_done:
    ret

; -------- EXIT --------

invalid_input:
    lea dx, invalid
    mov ah, 09h
    int 21h
    jmp main_menu

exit_program:
    mov ax, 4C00h
    int 21h









