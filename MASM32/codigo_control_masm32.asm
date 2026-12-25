;=============================================================================
; GENERADOR DE CÓDIGO DE CONTROL PARA FACTURACIÓN ELECTRÓNICA BOLIVIANA
; Versión MASM 32-bit para Windows - Limpia y Sin Debug
;
; Implementa el algoritmo oficial del Servicio de Impuestos Nacionales (SIN)
; Basado en código original de Alex Saavedra y Andy Montaño
;=============================================================================

.386
.model flat, stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\kernel32.inc
include \masm32\include\msvcrt.inc
includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\msvcrt.lib

.data
    ;-------------------------------------------------------------------------
    ; TABLAS PARA ALGORITMO VERHOEFF
    ;-------------------------------------------------------------------------
    d       db 0,1,2,3,4,5,6,7,8,9
            db 1,2,3,4,0,6,7,8,9,5
            db 2,3,4,0,1,7,8,9,5,6
            db 3,4,0,1,2,8,9,5,6,7
            db 4,0,1,2,3,9,5,6,7,8
            db 5,9,8,7,6,0,4,3,2,1
            db 6,5,9,8,7,1,0,4,3,2
            db 7,6,5,9,8,2,1,0,4,3
            db 8,7,6,5,9,3,2,1,0,4
            db 9,8,7,6,5,4,3,2,1,0
    
    p       db 0,1,2,3,4,5,6,7,8,9
            db 1,5,7,6,2,8,3,0,9,4
            db 5,8,0,3,7,9,6,1,4,2
            db 8,9,1,6,0,4,3,5,2,7
            db 9,4,5,3,1,2,6,8,7,0
            db 4,2,8,6,5,7,3,9,0,1
            db 2,7,9,3,8,0,6,4,1,5
            db 7,0,4,6,9,1,3,2,5,8
    
    inv     db 0,4,3,2,1,5,6,7,8,9

    base64_dict db "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/",0
    hex_digits db "0123456789ABCDEF",0
    
    newline db 13,10,0

.data?
    hStdIn dd ?
    hStdOut dd ?
    bytesRead dd ?
    bytesWritten dd ?
    
    buffer db 1024 dup(?)
    input_buffer db 2048 dup(?)
    
    numero_autorizacion db 50 dup(?)
    numero_factura db 50 dup(?)
    nit_cliente db 50 dup(?)
    fecha_transaccion db 50 dup(?)
    monto_transaccion db 50 dup(?)
    llave_dosificacion db 256 dup(?)
    
    factura_ver db 20 dup(?)
    nit_ver db 20 dup(?)
    fecha_ver db 20 dup(?)
    monto_ver db 20 dup(?)
    suma_str db 30 dup(?)
    cinco_digitos_ver db 20 dup(?)
    digitos_verhoeff db 10 dup(?)
    
    auth_concat db 50 dup(?)
    factura_concat db 50 dup(?)
    nit_concat db 50 dup(?)
    fecha_concat db 50 dup(?)
    monto_concat db 50 dup(?)
    
    all_concat db 500 dup(?)
    rc4_key db 300 dup(?)
    rc4_result db 500 dup(?)
    hex_output db 1000 dup(?)
    
    rc4_state db 256 dup(?)
    
    base64_cifrado db 100 dup(?)
    codigo_control db 50 dup(?)

    temp_buffer db 50 dup(?)
    substring db 30 dup(?)

    suma_total dd ?
    suma_parcial1 dd ?
    suma_parcial2 dd ?
    suma_parcial3 dd ?
    suma_parcial4 dd ?
    suma_parcial5 dd ?

    result_mult1 dd ?
    result_mult2 dd ?
    result_mult3 dd ?
    result_mult4 dd ?
    result_mult5 dd ?
    suma_final dd ?
    base64_result db 20 dup(?)

.code

start:
    invoke GetStdHandle, STD_INPUT_HANDLE
    mov hStdIn, eax
    invoke GetStdHandle, STD_OUTPUT_HANDLE
    mov hStdOut, eax
    
    ; Leer datos de entrada
    call read_all_input
    
    mov esi, OFFSET input_buffer
    
    push OFFSET numero_autorizacion
    push esi
    call extract_line
    mov esi, eax
    
    push OFFSET numero_factura
    push esi
    call extract_line
    mov esi, eax
    
    push OFFSET nit_cliente
    push esi
    call extract_line
    mov esi, eax
    
    push OFFSET fecha_transaccion
    push esi
    call extract_line
    mov esi, eax
    
    push OFFSET monto_transaccion
    push esi
    call extract_line
    mov esi, eax
    
    call process_monto

    push OFFSET llave_dosificacion
    push esi
    call extract_line
        
    ; PASO 1: Añadir dígitos Verhoeff
    push OFFSET numero_factura
    push OFFSET factura_ver
    call my_strcpy
    push 2
    push OFFSET factura_ver
    call add_verhoeff_digits
    
    push OFFSET nit_cliente
    push OFFSET nit_ver
    call my_strcpy
    push 2
    push OFFSET nit_ver
    call add_verhoeff_digits
    
    push OFFSET fecha_transaccion
    push OFFSET fecha_ver
    call my_strcpy
    push 2
    push OFFSET fecha_ver
    call add_verhoeff_digits
    
    push OFFSET monto_transaccion
    push OFFSET monto_ver
    call my_strcpy
    push 2
    push OFFSET monto_ver
    call add_verhoeff_digits
    
    ; Calcular suma total
    push 30
    push OFFSET suma_str
    call clear_buffer
    
    push OFFSET factura_ver
    push OFFSET suma_str
    call my_strcpy
    
    push OFFSET nit_ver
    call simple_add
    
    push OFFSET fecha_ver
    call simple_add
    
    push OFFSET monto_ver
    call simple_add
    
    ; Generar 5 dígitos Verhoeff
    push OFFSET suma_str
    push OFFSET cinco_digitos_ver
    call my_strcpy
    
    push 5
    push OFFSET cinco_digitos_ver
    call add_verhoeff_digits

    push OFFSET cinco_digitos_ver
    call my_strlen
    lea esi, [cinco_digitos_ver + eax - 5]
    push esi
    push OFFSET digitos_verhoeff
    call my_strcpy
    
    ; PASO 2: Extraer substrings y concatenar
    mov edi, 0
    
    movzx ecx, byte ptr [digitos_verhoeff]
    sub ecx, '0'
    inc ecx
    
    lea esi, [llave_dosificacion + edi]
    push ecx
    push esi
    push OFFSET substring
    call extract_substring
    add edi, ecx
    
    push OFFSET numero_autorizacion
    push OFFSET auth_concat
    call my_strcpy
    push OFFSET substring
    push OFFSET auth_concat
    call my_strcat
    
    movzx ecx, byte ptr [digitos_verhoeff+1]
    sub ecx, '0'
    inc ecx
    
    lea esi, [llave_dosificacion + edi]
    push ecx
    push esi
    push OFFSET substring
    call extract_substring
    add edi, ecx
    
    push OFFSET factura_ver
    push OFFSET factura_concat
    call my_strcpy
    push OFFSET substring
    push OFFSET factura_concat
    call my_strcat
    
    movzx ecx, byte ptr [digitos_verhoeff+2]
    sub ecx, '0'
    inc ecx
    
    lea esi, [llave_dosificacion + edi]
    push ecx
    push esi
    push OFFSET substring
    call extract_substring
    add edi, ecx
    
    push OFFSET nit_ver
    push OFFSET nit_concat
    call my_strcpy
    push OFFSET substring
    push OFFSET nit_concat
    call my_strcat
    
    movzx ecx, byte ptr [digitos_verhoeff+3]
    sub ecx, '0'
    inc ecx
    
    lea esi, [llave_dosificacion + edi]
    push ecx
    push esi
    push OFFSET substring
    call extract_substring
    add edi, ecx
    
    push OFFSET fecha_ver
    push OFFSET fecha_concat
    call my_strcpy
    push OFFSET substring
    push OFFSET fecha_concat
    call my_strcat
    
    movzx ecx, byte ptr [digitos_verhoeff+4]
    sub ecx, '0'
    inc ecx
    
    lea esi, [llave_dosificacion + edi]
    push ecx
    push esi
    push OFFSET substring
    call extract_substring
    add edi, ecx
    
    push OFFSET monto_ver
    push OFFSET monto_concat
    call my_strcpy
    push OFFSET substring
    push OFFSET monto_concat
    call my_strcat
    
    ; PASO 3: Cifrado RC4
    push 500
    push OFFSET all_concat
    call clear_buffer
    
    push OFFSET auth_concat
    push OFFSET all_concat
    call my_strcpy
    push OFFSET factura_concat
    push OFFSET all_concat
    call my_strcat
    push OFFSET nit_concat
    push OFFSET all_concat
    call my_strcat
    push OFFSET fecha_concat
    push OFFSET all_concat
    call my_strcat
    push OFFSET monto_concat
    push OFFSET all_concat
    call my_strcat
    
    push OFFSET llave_dosificacion
    push OFFSET rc4_key
    call my_strcpy
    push OFFSET digitos_verhoeff
    push OFFSET rc4_key
    call my_strcat
    
    push OFFSET all_concat
    call my_strlen
    mov edx, eax
    
    push edx
    push OFFSET rc4_result
    push OFFSET rc4_key
    push OFFSET all_concat
    call alleged_rc4
    
    push edx
    push OFFSET hex_output
    push OFFSET rc4_result
    call to_hex

    ; PASO 4: Calcular sumatorias
    mov suma_total, 0
    mov suma_parcial1, 0
    mov suma_parcial2, 0
    mov suma_parcial3, 0
    mov suma_parcial4, 0
    mov suma_parcial5, 0
    
    push OFFSET hex_output
    call my_strlen
    mov ecx, eax
    
    xor ebx, ebx

paso4_loop:
    cmp ebx, ecx
    jge paso4_done
    
    movzx eax, byte ptr [hex_output + ebx]
    
    add suma_total, eax
    
    mov eax, ebx
    xor edx, edx
    mov edi, 5
    div edi
    
    movzx eax, byte ptr [hex_output + ebx]
    
    cmp edx, 0
    je add_to_sum1
    cmp edx, 1
    je add_to_sum2
    cmp edx, 2
    je add_to_sum3
    cmp edx, 3
    je add_to_sum4
    cmp edx, 4
    je add_to_sum5
    jmp next_byte
    
add_to_sum1:
    add suma_parcial1, eax
    jmp next_byte
add_to_sum2:
    add suma_parcial2, eax
    jmp next_byte
add_to_sum3:
    add suma_parcial3, eax
    jmp next_byte
add_to_sum4:
    add suma_parcial4, eax
    jmp next_byte
add_to_sum5:
    add suma_parcial5, eax
    
next_byte:
    inc ebx
    jmp paso4_loop

paso4_done:
    
    ; PASO 5: Cálculos finales
    movzx edi, byte ptr [digitos_verhoeff]
    sub edi, '0'
    movzx esi, byte ptr [digitos_verhoeff+1]
    sub esi, '0'
    movzx eax, byte ptr [digitos_verhoeff+2]
    sub eax, '0'
    push eax  ; DV3
    movzx eax, byte ptr [digitos_verhoeff+3]
    sub eax, '0'
    push eax  ; DV4
    movzx eax, byte ptr [digitos_verhoeff+4]
    sub eax, '0'
    push eax  ; DV5
    
    mov eax, suma_total
    test eax, eax
    jz skip_calc1
    mul suma_parcial1
    inc edi
    cmp edi, 0
    je skip_calc1
    div edi
    mov result_mult1, eax
    dec edi
    jmp show_calc1
skip_calc1:
    mov result_mult1, 0
show_calc1:
    
    mov eax, suma_total
    test eax, eax
    jz skip_calc2
    mul suma_parcial2
    inc esi
    cmp esi, 0
    je skip_calc2
    div esi
    mov result_mult2, eax
    dec esi
    jmp show_calc2
skip_calc2:
    mov result_mult2, 0
show_calc2:
    
    pop eax  ; DV5
    push eax ; Guardar de nuevo
    pop eax  ; DV5
    pop ebx  ; DV4
    pop ecx  ; DV3
    push ebx ; Guardar DV4
    push eax ; Guardar DV5
    
    mov eax, suma_total
    test eax, eax
    jz skip_calc3
    mul suma_parcial3
    inc ecx
    cmp ecx, 0
    je skip_calc3
    div ecx
    mov result_mult3, eax
    jmp show_calc3
skip_calc3:
    mov result_mult3, 0
show_calc3:
    
    pop eax  ; DV5
    pop ecx  ; DV4
    push eax ; Guardar DV5
    
    mov eax, suma_total
    test eax, eax
    jz skip_calc4
    mul suma_parcial4
    inc ecx
    cmp ecx, 0
    je skip_calc4
    div ecx
    mov result_mult4, eax
    jmp show_calc4
skip_calc4:
    mov result_mult4, 0
show_calc4:
    
    pop ecx  ; DV5
    
    mov eax, suma_total
    test eax, eax
    jz skip_calc5
    mul suma_parcial5
    inc ecx
    cmp ecx, 0
    je skip_calc5
    div ecx
    mov result_mult5, eax
    jmp show_calc5
skip_calc5:
    mov result_mult5, 0
show_calc5:
   
   mov eax, result_mult1
   add eax, result_mult2
   add eax, result_mult3
   add eax, result_mult4
   add eax, result_mult5
   mov suma_final, eax
   
   push OFFSET base64_result
   push suma_final
   call base64_encode

   ; PASO 6: Código final
   push OFFSET base64_result
   call my_strlen
   push eax
   push OFFSET base64_cifrado
   push OFFSET rc4_key
   push OFFSET base64_result
   call alleged_rc4
   
   push OFFSET base64_cifrado
   call my_strlen
   push eax
   push OFFSET codigo_control
   push OFFSET base64_cifrado
   call to_hex
   
   push OFFSET temp_buffer
   push OFFSET codigo_control
   call format_codigo_control
   
   ; Mostrar resultado final
   push OFFSET temp_buffer
   call print_string
   call print_newline
   
   invoke ExitProcess, 0

print_string:
    push ebp
    mov ebp, esp
    push eax
    push edx
    
    mov edx, [ebp+8]
    push edx
    call my_strlen
    
    invoke WriteFile, hStdOut, edx, eax, ADDR bytesWritten, NULL
    
    pop edx
    pop eax
    pop ebp
    ret 4

print_newline:
    push OFFSET newline
    call print_string
    ret

my_strlen:
    push ebp
    mov ebp, esp
    push edi
    
    mov edi, [ebp+8]
    xor eax, eax
    
strlen_loop:
    cmp byte ptr [edi + eax], 0
    je strlen_done
    inc eax
    jmp strlen_loop
    
strlen_done:
    pop edi
    pop ebp
    ret 4

my_strcpy:
    push ebp
    mov ebp, esp
    push eax
    push esi
    push edi
    
    mov edi, [ebp+8]
    mov esi, [ebp+12]
    
strcpy_loop:
    lodsb
    stosb
    test al, al
    jnz strcpy_loop
    
    pop edi
    pop esi
    pop eax
    pop ebp
    ret 8

my_strcat:
    push ebp
    mov ebp, esp
    push eax
    push esi
    push edi
    
    mov edi, [ebp+8]
    mov esi, [ebp+12]
    
    push edi
    call my_strlen
    add edi, eax
    
strcat_loop:
    lodsb
    test al, al
    jz strcat_done
    stosb
    jmp strcat_loop
    
strcat_done:
    mov byte ptr [edi], 0
    
    pop edi
    pop esi
    pop eax
    pop ebp
    ret 8

str_to_int:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    
    mov esi, [ebp+8]
    xor eax, eax
    xor ebx, ebx
    
str_to_int_loop:
    movzx ebx, byte ptr [esi]
    test ebx, ebx
    jz str_to_int_done
    cmp ebx, '0'
    jb str_to_int_done
    cmp ebx, '9'
    ja str_to_int_done
    sub ebx, '0'
    imul eax, 10
    add eax, ebx
    inc esi
    jmp str_to_int_loop
    
str_to_int_done:
    pop esi
    pop ebx
    pop ebp
    ret 4

int_to_str:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edx
    push edi
    
    mov eax, [ebp+8]
    mov edi, [ebp+12]
    
    test eax, eax
    jnz int_not_zero
    mov byte ptr [edi], '0'
    mov byte ptr [edi + 1], 0
    jmp int_to_str_done
    
int_not_zero:
    mov ebx, edi
    add edi, 19
    mov byte ptr [edi], 0
    dec edi
    
    mov ecx, 10
int_convert_loop:
    xor edx, edx
    div ecx
    add dl, '0'
    mov [edi], dl
    dec edi
    test eax, eax
    jnz int_convert_loop
    
    inc edi
    push edi
    push ebx
    call my_strcpy
    
int_to_str_done:
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 8

read_all_input:
    push ebp
    mov ebp, esp
    
    push 2048
    push OFFSET input_buffer
    call clear_buffer
    
    invoke ReadFile, hStdIn, ADDR input_buffer, 2048, ADDR bytesRead, NULL
    
    pop ebp
    ret

extract_line:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    xor ecx, ecx
    
extract_line_loop:
    movzx eax, byte ptr [esi]
    
    cmp al, 10
    je end_line
    cmp al, 13
    je skip_cr
    cmp al, 0
    je end_string
    
    mov [edi + ecx], al
    inc ecx
    inc esi
    jmp extract_line_loop
    
skip_cr:
    inc esi
    cmp byte ptr [esi], 10
    jne extract_line_loop
    
end_line:
    mov byte ptr [edi + ecx], 0
    inc esi
    jmp extract_line_done
    
end_string:
    mov byte ptr [edi + ecx], 0
    
extract_line_done:
    mov eax, esi
    
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret 8

process_monto:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push esi
    
    mov esi, OFFSET monto_transaccion
    xor ecx, ecx
    
find_decimal:
    movzx eax, byte ptr [esi + ecx]
    test eax, eax
    jz no_decimal
    
    cmp al, ','
    je found_decimal
    cmp al, '.'
    je found_decimal
    
    inc ecx
    jmp find_decimal
    
found_decimal:
    mov byte ptr [esi + ecx], 0
    
    movzx eax, byte ptr [esi + ecx + 1]
    test eax, eax
    jz no_decimal
    
    cmp al, '5'
    jl process_monto_done
    
    push OFFSET monto_transaccion
    call str_to_int
    inc eax
    push OFFSET monto_transaccion
    push eax
    call int_to_str
    jmp process_monto_done
    
no_decimal:
    
process_monto_done:
    pop esi
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret

clear_buffer:
    push ebp
    mov ebp, esp
    push eax
    push ecx
    push edi
    
    mov edi, [ebp+8]
    mov ecx, [ebp+12]
    xor al, al
    rep stosb
    
    pop edi
    pop ecx
    pop eax
    pop ebp
    ret 8

add_verhoeff_digits:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, [ebp+8]
    mov ecx, [ebp+12]
    
    push esi
    call my_strlen
    lea edi, [esi + eax]
    
verhoeff_digit_loop:
    test ecx, ecx
    jz verhoeff_digits_done
    
    push esi
    call verhoeff_check_digit_safe
    
    add al, '0'
    mov [edi], al
    inc edi
    
    mov byte ptr [edi], 0
    
    dec ecx
    jmp verhoeff_digit_loop
    
verhoeff_digits_done:
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret 8

verhoeff_check_digit_safe:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, [ebp+8]
    
    push esi
    call my_strlen
    test eax, eax
    jz verhoeff_return_zero
    
    push 50
    push OFFSET temp_buffer
    call clear_buffer
    
    mov edi, OFFSET temp_buffer
    mov byte ptr [edi], '0'
    inc edi
    
    push esi
    call my_strlen
    mov ecx, eax
    lea esi, [esi + eax - 1]
    
verhoeff_copy_loop:
    test ecx, ecx
    jz verhoeff_copy_done
    
    mov al, [esi]
    cmp al, '0'
    jb verhoeff_skip_char
    cmp al, '9'
    ja verhoeff_skip_char
    
    mov [edi], al
    inc edi
    
verhoeff_skip_char:
    dec esi
    dec ecx
    jmp verhoeff_copy_loop
    
verhoeff_copy_done:
    mov byte ptr [edi], 0
    
    mov esi, OFFSET temp_buffer
    xor ebx, ebx
    xor ecx, ecx
    
verhoeff_process_loop:
    movzx eax, byte ptr [esi]
    test al, al
    jz verhoeff_get_result
    
    cmp al, '0'
    jb verhoeff_next_char
    cmp al, '9'
    ja verhoeff_next_char
    
    sub al, '0'
    
    mov edi, ebx
    and edi, 7
    imul edi, 10
    add edi, eax
    
    cmp edi, 79
    ja verhoeff_next_char
    
    movzx eax, byte ptr [p + edi]
    
    imul edi, ecx, 10
    add edi, eax
    
    cmp edi, 99
    ja verhoeff_next_char
    
    movzx ecx, byte ptr [d + edi]
    
verhoeff_next_char:
    inc esi
    inc ebx
    jmp verhoeff_process_loop
    
verhoeff_get_result:
    cmp ecx, 9
    ja verhoeff_return_zero
    
    movzx eax, byte ptr [inv + ecx]
    jmp verhoeff_exit
    
verhoeff_return_zero:
    xor eax, eax
    
verhoeff_exit:
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret 4

simple_add:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov esi, [ebp+8]
    
    push esi
    call my_strlen
    test eax, eax
    jz simple_add_done
    
    push 50
    push OFFSET temp_buffer
    call clear_buffer
    
    push esi
    call my_strlen
    mov ecx, eax
    
    push OFFSET suma_str
    call my_strlen
    mov edx, eax
    
    test edx, edx
    jnz do_simple_add
    
    push esi
    push OFFSET suma_str
    call my_strcpy
    jmp simple_add_done
    
do_simple_add:
    mov edi, OFFSET temp_buffer
    add edi, 30
    mov byte ptr [edi], 0
    dec edi
    
    lea esi, [esi + ecx - 1]
    lea ebx, [suma_str + edx - 1]
    
    xor al, al
    
simple_digit_loop:
    xor ah, ah
    cmp esi, [ebp+8]
    jl simple_no_more_num
    mov ah, [esi]
    sub ah, '0'
    dec esi
    
simple_no_more_num:
    xor dl, dl
    cmp ebx, OFFSET suma_str
    jl simple_no_more_sum
    mov dl, [ebx]
    sub dl, '0'
    dec ebx
    
simple_no_more_sum:
    add ah, dl
    add ah, al
    
    xor al, al
    cmp ah, 9
    jle simple_no_carry
    sub ah, 10
    mov al, 1
    
simple_no_carry:
    add ah, '0'
    mov [edi], ah
    dec edi
    
    cmp esi, [ebp+8]
    jge simple_digit_loop
    cmp ebx, OFFSET suma_str
    jge simple_digit_loop
    test al, al
    jnz simple_final_carry
    jmp simple_copy_result
    
simple_final_carry:
    mov byte ptr [edi], '1'
    dec edi
    
simple_copy_result:
    inc edi
    
simple_skip_zeros:
    cmp byte ptr [edi], '0'
    jne simple_found_start
    inc edi
    cmp byte ptr [edi], 0
    jne simple_skip_zeros
    dec edi
    
simple_found_start:
    push edi
    push OFFSET suma_str
    call my_strcpy
    
simple_add_done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 4

extract_substring:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push esi
    push edi
    
    mov edi, [ebp+8]
    mov esi, [ebp+12]
    mov ebx, [ebp+16]
    mov ecx, 0
    
extract_sub_loop:
    cmp ecx, ebx
    je extract_sub_done
    
    movzx eax, byte ptr [esi]
    test eax, eax
    jz extract_sub_done
    
    mov [edi], al
    inc esi
    inc edi
    inc ecx
    jmp extract_sub_loop
    
extract_sub_done:
    mov byte ptr [edi], 0
    
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 12

alleged_rc4:
    push ebp
    mov ebp, esp
    pushad
    
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov ebx, [ebp+16]
    
    push edi
    call my_strlen
    push eax
    
    mov edx, [ebp+20]
    push edx
    
    xor eax, eax
rc4_init_loop:
    mov byte ptr [rc4_state + eax], al
    inc eax
    cmp eax, 256
    jl rc4_init_loop
    
    xor eax, eax
    xor ecx, ecx
    
rc4_ksa_loop:
    movzx edx, byte ptr [rc4_state + eax]
    add ecx, edx
    
    push eax
    push ecx
    xor edx, edx
    div dword ptr [esp+12]
    mov edi, [ebp+12]
    movzx edx, byte ptr [edi + edx]
    pop ecx
    pop eax
    
    add ecx, edx
    and ecx, 0FFh
    
    mov dl, byte ptr [rc4_state + eax]
    mov dh, byte ptr [rc4_state + ecx]
    mov byte ptr [rc4_state + eax], dh
    mov byte ptr [rc4_state + ecx], dl
    
    inc eax
    cmp eax, 256
    jl rc4_ksa_loop
    
    xor eax, eax
    xor ecx, ecx
    xor edi, edi
    
rc4_prga_loop:
    cmp edi, [esp]
    jge rc4_done
    
    inc eax
    and eax, 0FFh
    
    movzx edx, byte ptr [rc4_state + eax]
    add ecx, edx
    and ecx, 0FFh
    
    mov dl, byte ptr [rc4_state + eax]
    mov dh, byte ptr [rc4_state + ecx]
    mov byte ptr [rc4_state + eax], dh
    mov byte ptr [rc4_state + ecx], dl
    
    movzx edx, byte ptr [rc4_state + eax]
    push eax
    movzx eax, byte ptr [rc4_state + ecx]
    add edx, eax
    and edx, 0FFh
    movzx edx, byte ptr [rc4_state + edx]
    pop eax
    
    xor dl, byte ptr [esi + edi]
    mov byte ptr [ebx + edi], dl
    
    inc edi
    jmp rc4_prga_loop
    
rc4_done:
    mov byte ptr [ebx + edi], 0
    
    add esp, 8
    
    popad
    pop ebp
    ret 16

to_hex:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov ecx, [ebp+16]
    
    xor ebx, ebx
to_hex_loop:
    cmp ebx, ecx
    jge to_hex_done
    
    movzx eax, byte ptr [esi + ebx]
    
    mov edx, eax
    shr edx, 4
    movzx edx, byte ptr [hex_digits + edx]
    mov [edi], dl
    inc edi
    
    and eax, 0Fh
    movzx eax, byte ptr [hex_digits + eax]
    mov [edi], al
    inc edi
    
    inc ebx
    jmp to_hex_loop
    
to_hex_done:
    mov byte ptr [edi], 0
    
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 12

base64_encode:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov eax, [ebp+8]
    mov edi, [ebp+12]
    
    test eax, eax
    jnz base64_not_zero
    
    movzx ecx, byte ptr [base64_dict]
    mov [edi], cl
    mov byte ptr [edi + 1], 0
    jmp base64_done
    
base64_not_zero:
    mov ecx, 64
    mov esi, edi
    
base64_digit_loop:
    xor edx, edx
    div ecx
    
    movzx ebx, byte ptr [base64_dict + edx]
    mov [edi], bl
    inc edi
    
    test eax, eax
    jz base64_invert
    
    jmp base64_digit_loop
    
base64_invert:
    mov byte ptr [edi], 0
    
    push esi
    call reverse_string
    
base64_done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 8

reverse_string:
    push ebp
    mov ebp, esp
    push eax
    push ecx
    push esi
    push edi
    
    mov esi, [ebp+8]
    
    push esi
    call my_strlen
    mov ecx, eax
    
    cmp ecx, 1
    jle reverse_done
    
    lea edi, [esi + ecx - 1]
    shr ecx, 1
    
reverse_loop:
    mov al, [esi]
    mov ah, [edi]
    mov [esi], ah
    mov [edi], al
    
    inc esi
    dec edi
    
    dec ecx
    jnz reverse_loop
    
reverse_done:
    pop edi
    pop esi
    pop ecx
    pop eax
    pop ebp
    ret 4

format_codigo_control:
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    
    push esi
    call my_strlen
    mov ecx, eax
    
    cmp ecx, 10
    jle format_process
    mov ecx, 10
    
format_process:
    xor eax, eax
    
format_copy_loop:
    cmp eax, ecx
    jge format_done
    
    mov bl, [esi + eax]
    mov [edi], bl
    inc eax
    
    cmp eax, ecx
    jge format_done
    
    mov bl, [esi + eax]
    mov [edi + 1], bl
    inc eax
    
    add edi, 2
    
    cmp eax, ecx
    jge format_done
    
    mov byte ptr [edi], '-'
    inc edi
    
    jmp format_copy_loop
    
format_done:
    mov byte ptr [edi], 0
    
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 8

end start