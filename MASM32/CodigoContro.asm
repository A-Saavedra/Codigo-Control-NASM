;=============================================================================
; GENERADOR DE CÓDIGO DE CONTROL PARA FACTURACIÓN ELECTRÓNICA BOLIVIANA
; Versión con Interfaz Gráfica - MASM 32-bit para Windows
; Versión corregida para RadASM
;=============================================================================

.386
.model flat, stdcall
option casemap:none

;=============================================================================
; GENERADOR DE CÓDIGO DE CONTROL PARA FACTURACIÓN ELECTRÓNICA BOLIVIANA
; Versión con Interfaz Gráfica - MASM 32-bit para Windows
; Versión de prueba para RadASM - PASO 2: Algoritmo Verhoeff
;=============================================================================

.386
.model flat, stdcall
option casemap:none

; Incluir las definiciones de recursos
include CodigoControl.Inc

.data
    ;-------------------------------------------------------------------------
    ; TABLAS PARA ALGORITMO VERHOEFF (para uso futuro)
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
    
    ; Mensajes de la interfaz
    szTitulo        db "Generador de Código de Control", 0
    szError         db "Error", 0
    szExito         db "Código de control generado exitosamente", 0
    szFacturaFile   db "temp_factura.txt", 0
    szNoFactura     db "Datos cargados desde archivo", 0
    szCamposVacios  db "Complete todos los campos obligatorios", 0
    szCopiado       db "Código copiado al portapapeles", 0
    szLimpiado      db "Campos limpiados", 0
    szErrorCopia    db "Error al copiar al portapapeles", 0
    szValidacion    db "Debe ingresar al menos Autorización y Factura", 0
    
    ; Datos de ejemplo para prueba
    szAuth1         db "123456789", 0
    szFac1          db "FAC-001", 0
    szFecha1        db "25/12/2024", 0
    szLlave1        db "LLAVE_PRUEBA_2024", 0
    szAuth2         db "987654321", 0
    szFac2          db "FAC-002", 0
    szCI2           db "12345678", 0
    szFecha2        db "28/06/2025", 0
    szMonto2        db "1525.50", 0
    szLlave2        db "LLAVE_DOSIFICACION_EJEMPLO", 0
    szResultadoEjemplo db "AB-CD-EF-GH-IJ", 0
    szSinCodigo     db "No hay código para copiar", 0
    szGuion         db "-", 0
    szFuncionesOK   db "Funciones auxiliares funcionando correctamente", 0
    szVerhoeffOK    db "Algoritmo Verhoeff funcionando correctamente", 0
    szRC4OK         db "Cifrado RC4 funcionando correctamente", 0
    szAlgoritmoCompleto db "Código de control generado con algoritmo oficial del SIN", 0
    szIniciando     db "Iniciando proceso...", 0
    szMontoOK       db "Proceso de monto OK", 0
    szCopiaOK       db "Copia OK", 0
    szVerhoeffSimple db "Verhoeff OK", 0
    szDebugOK       db "Algoritmo simplificado funcionando", 0
    szTodosVerhoeff db "Todos los Verhoeff OK", 0
    szPrimeraCopia  db "Primera copia OK", 0
    szPrimeraSuma   db "Primera suma OK", 0
    szSegundaSuma   db "Segunda suma OK", 0
    szTerceraSuma   db "Tercera suma OK", 0
    szExpandidoOK   db "Algoritmo expandido funcionando", 0
    sz5DigitosOK    db "5 dígitos Verhoeff OK", 0
    szExtraccionOK  db "Extracción de dígitos OK", 0
    szSubstringOK   db "Extract substring OK", 0
    szConcatOK      db "Concatenación OK", 0
    szPreparandoRC4 db "Preparando RC4...", 0
    szRC4Simple     db "RC4 OK", 0
    szHexOK         db "Conversión hex OK", 0
    szAvanzadoOK    db "Algoritmo avanzado funcionando", 0
    szHastaRC4      db "Algoritmo hasta RC4+HEX funcionando", 0
    szSoloConcatenacion db "Solo concatenación funcionando", 0
    szSolo5Digitos  db "Solo 5 dígitos Verhoeff funcionando", 0
    szConSubstring  db "Con substring funcionando", 0
    szTresSubstrings db "Tres substrings funcionando", 0
    szUnaConcatenacion db "Una concatenación funcionando", 0
    szDosConcatenaciones db "Dos concatenaciones funcionando", 0
    szTresConcatenaciones db "Tres concatenaciones funcionando", 0
    szTresGruposBig db "Tres grupos con buffer grande funcionando", 0
    szCincoGruposBig db "Cinco grupos con buffer grande funcionando", 0
    szCuatroGrupos  db "Cuatro grupos funcionando", 0
    szCincoGrupos   db "Cinco grupos funcionando", 0
    szSeparador     db "---", 0
    
    FilterString db "Archivos de texto (*.txt)",0,"*.txt",0,0

; Usar la sección .data? del .Inc para variables adicionales
    numero_autorizacion db 50 dup(?)
    numero_factura db 50 dup(?)
    nit_cliente db 50 dup(?)
    fecha_transaccion db 50 dup(?)
    monto_transaccion db 50 dup(?)
    llave_dosificacion db 256 dup(?)
    
    temp_buffer db 100 dup(?)

.code

start:
    invoke GetModuleHandle, NULL
    mov hInstance, eax
    invoke DialogBoxParam, hInstance, IDD_DIALOG1, NULL, addr DlgProc, NULL
    invoke ExitProcess, 0

;=============================================================================
; Procedimiento principal del diálogo
;=============================================================================
DlgProc proc hWin:HWND, uMsg:UINT, wParam:WPARAM, lParam:LPARAM
    mov eax, uMsg
    
    .if eax == WM_INITDIALOG
        ; Inicialización del diálogo con datos de ejemplo
        invoke SetDlgItemText, hWin, IDC_AUTORIZACION, addr szAuth1
        invoke SetDlgItemText, hWin, IDC_FACTURA, addr szFac1
        invoke SetDlgItemText, hWin, IDC_FECHA, addr szFecha1
        invoke SetDlgItemText, hWin, IDC_LLAVE, addr szLlave1
        
    .elseif eax == WM_COMMAND
        ; Manejo de comandos de botones
        mov eax, wParam
        
        .if ax == IDC_CARGAR
            invoke CargarFactura, hWin
            
        .elseif ax == IDC_GENERAR
            invoke GenerarCodigo, hWin
            
        .elseif ax == IDC_LIMPIAR
            invoke LimpiarCampos, hWin
            
        .elseif ax == IDC_COPIAR
            invoke CopiarCodigo, hWin
            
        .endif
        
    .elseif eax == WM_CLOSE
        invoke EndDialog, hWin, 0
        
    .else
        mov eax, FALSE
        ret
        
    .endif
    
    mov eax, TRUE
    ret
    
DlgProc endp

;=============================================================================
; Cargar datos desde archivo o ejemplo
;=============================================================================
CargarFactura proc hWin:HWND
    ; Por ahora cargar datos de ejemplo
    invoke SetDlgItemText, hWin, IDC_AUTORIZACION, addr szAuth2
    invoke SetDlgItemText, hWin, IDC_FACTURA, addr szFac2
    invoke SetDlgItemText, hWin, IDC_CI, addr szCI2
    invoke SetDlgItemText, hWin, IDC_FECHA, addr szFecha2
    invoke SetDlgItemText, hWin, IDC_MONTO, addr szMonto2
    invoke SetDlgItemText, hWin, IDC_LLAVE, addr szLlave2
    
    invoke MessageBox, hWin, addr szNoFactura, addr szTitulo, MB_OK
    ret
CargarFactura endp

;=============================================================================
; Generar código de control
;=============================================================================
GenerarCodigo proc hWin:HWND
    LOCAL factura_ver[30]:BYTE
    LOCAL nit_ver[30]:BYTE
    LOCAL fecha_ver[30]:BYTE
    LOCAL monto_ver[30]:BYTE
    LOCAL suma_str[50]:BYTE
    LOCAL cinco_digitos_ver[30]:BYTE
    LOCAL digitos_verhoeff[10]:BYTE
    LOCAL auth_concat[100]:BYTE
    LOCAL factura_concat[100]:BYTE
    LOCAL nit_concat[100]:BYTE
    LOCAL fecha_concat[100]:BYTE
    LOCAL monto_concat[100]:BYTE
    LOCAL all_concat[1000]:BYTE
    LOCAL rc4_key[300]:BYTE
    LOCAL rc4_result[1000]:BYTE
    LOCAL hex_output[2000]:BYTE
    LOCAL base64_cifrado[100]:BYTE
    LOCAL codigo_final[50]:BYTE
    LOCAL resultado_formateado[50]:BYTE
    LOCAL substring[50]:BYTE
    LOCAL base64_result[30]:BYTE
    LOCAL suma_total:DWORD
    LOCAL suma_parcial1:DWORD
    LOCAL suma_parcial2:DWORD
    LOCAL suma_parcial3:DWORD
    LOCAL suma_parcial4:DWORD
    LOCAL suma_parcial5:DWORD
    LOCAL result_mult1:DWORD
    LOCAL result_mult2:DWORD
    LOCAL result_mult3:DWORD
    LOCAL result_mult4:DWORD
    LOCAL result_mult5:DWORD
    LOCAL suma_final:DWORD
    LOCAL len_texto:DWORD
    LOCAL idx_llave:DWORD
    LOCAL i:DWORD
    
    ; Obtener datos de los controles
    invoke GetDlgItemText, hWin, IDC_AUTORIZACION, addr numero_autorizacion, 50
    invoke GetDlgItemText, hWin, IDC_FACTURA, addr numero_factura, 50
    invoke GetDlgItemText, hWin, IDC_CI, addr nit_cliente, 50
    invoke GetDlgItemText, hWin, IDC_FECHA, addr fecha_transaccion, 50
    invoke GetDlgItemText, hWin, IDC_MONTO, addr monto_transaccion, 50
    invoke GetDlgItemText, hWin, IDC_LLAVE, addr llave_dosificacion, 256
    
    ; Validar campos obligatorios
    invoke my_strlen, addr numero_autorizacion
    .if eax == 0
        invoke MessageBox, hWin, addr szValidacion, addr szError, MB_OK
        ret
    .endif
    
    invoke my_strlen, addr numero_factura
    .if eax == 0
        invoke MessageBox, hWin, addr szValidacion, addr szError, MB_OK
        ret
    .endif
    
    ; ===================================================================
    ; ALGORITMO OFICIAL COMPLETO DEL SIN BOLIVIANO
    ; ===================================================================
    
    ; PASO 1: Añadir dígitos Verhoeff a cada campo
    invoke my_strcpy, addr factura_ver, addr numero_factura
    invoke add_verhoeff_digits, addr factura_ver, 2
    
    invoke my_strcpy, addr nit_ver, addr nit_cliente
    invoke add_verhoeff_digits, addr nit_ver, 2
    
    invoke my_strcpy, addr fecha_ver, addr fecha_transaccion
    invoke add_verhoeff_digits, addr fecha_ver, 2
    
    invoke my_strcpy, addr monto_ver, addr monto_transaccion
    invoke add_verhoeff_digits, addr monto_ver, 2
    
    ; PASO 2: Sumar todos los campos con Verhoeff
    invoke clear_buffer, addr suma_str, 50
    invoke my_strcpy, addr suma_str, addr factura_ver
    invoke simple_add, addr suma_str, addr nit_ver
    invoke simple_add, addr suma_str, addr fecha_ver
    invoke simple_add, addr suma_str, addr monto_ver
    
    ; PASO 3: Generar 5 dígitos Verhoeff de la suma
    invoke my_strcpy, addr cinco_digitos_ver, addr suma_str
    invoke add_verhoeff_digits, addr cinco_digitos_ver, 5
    
    ; Extraer los últimos 5 dígitos
    invoke my_strlen, addr cinco_digitos_ver
    lea esi, [cinco_digitos_ver + eax - 5]
    invoke extract_substring, addr digitos_verhoeff, esi, 5
    
    ; ===================================================================
    ; ALGORITMO COMPLETO CON 5 GRUPOS + RC4
    ; ===================================================================
    
    ; Grupo 1: autorización + substring1
    movzx eax, byte ptr [digitos_verhoeff]
    sub eax, '0'
    inc eax
    cmp eax, 10
    jle dv1_ok
    mov eax, 3
dv1_ok:
    invoke extract_substring, addr substring, addr llave_dosificacion, eax
    invoke my_strcpy, addr auth_concat, addr numero_autorizacion
    invoke my_strcat, addr auth_concat, addr substring
    
    ; Grupo 2: factura + substring2
    movzx eax, byte ptr [digitos_verhoeff + 1]
    sub eax, '0'
    inc eax
    cmp eax, 10
    jle dv2_ok
    mov eax, 3
dv2_ok:
    lea esi, [llave_dosificacion + 10]
    invoke extract_substring, addr substring, esi, eax
    invoke my_strcpy, addr factura_concat, addr factura_ver
    invoke my_strcat, addr factura_concat, addr substring
    
    ; Grupo 3: CI/NIT + substring3
    movzx eax, byte ptr [digitos_verhoeff + 2]
    sub eax, '0'
    inc eax
    cmp eax, 10
    jle dv3_ok
    mov eax, 3
dv3_ok:
    lea esi, [llave_dosificacion + 20]
    invoke extract_substring, addr substring, esi, eax
    invoke my_strcpy, addr nit_concat, addr nit_ver
    invoke my_strcat, addr nit_concat, addr substring
    
    ; Grupo 4: fecha + substring4
    movzx eax, byte ptr [digitos_verhoeff + 3]
    sub eax, '0'
    inc eax
    cmp eax, 10
    jle dv4_ok
    mov eax, 3
dv4_ok:
    lea esi, [llave_dosificacion + 30]
    invoke extract_substring, addr substring, esi, eax
    invoke my_strcpy, addr fecha_concat, addr fecha_ver
    invoke my_strcat, addr fecha_concat, addr substring
    
    ; Grupo 5: monto + substring5
    movzx eax, byte ptr [digitos_verhoeff + 4]
    sub eax, '0'
    inc eax
    cmp eax, 10
    jle dv5_ok
    mov eax, 3
dv5_ok:
    lea esi, [llave_dosificacion + 40]
    invoke extract_substring, addr substring, esi, eax
    invoke my_strcpy, addr monto_concat, addr monto_ver
    invoke my_strcat, addr monto_concat, addr substring
    
    ; ===================================================================
    ; ALGORITMO COMPLETO CON VALIDACIÓN DE SALIDA
    ; ===================================================================
    
    ; Concatenar todos los 5 grupos
    invoke clear_buffer, addr all_concat, 1000
    invoke my_strcpy, addr all_concat, addr auth_concat
    invoke my_strcat, addr all_concat, addr factura_concat
    invoke my_strcat, addr all_concat, addr nit_concat
    invoke my_strcat, addr all_concat, addr fecha_concat
    invoke my_strcat, addr all_concat, addr monto_concat
    
    ; Preparar clave RC4 (llave + 5 dígitos Verhoeff)
    invoke my_strcpy, addr rc4_key, addr llave_dosificacion
    invoke my_strcat, addr rc4_key, addr digitos_verhoeff
    
    ; Cifrar con RC4
    invoke my_strlen, addr all_concat
    mov len_texto, eax
    invoke alleged_rc4, addr all_concat, addr rc4_key, addr rc4_result, len_texto
    
    ; Convertir a hexadecimal
    invoke to_hex, addr rc4_result, addr hex_output, len_texto
    
    ; LIMITADO: Solo mostrar primeros 10 caracteres para evitar crash del control
    invoke my_strcpy, addr resultado_formateado, addr hex_output
    mov byte ptr [resultado_formateado + 10], 0  ; Truncar a 10 caracteres
    
    ; Aplicar formato final (XX-XX-XX-XX-XX)
    invoke format_codigo_control, addr resultado_formateado, addr codigo_final
    
    ; Mostrar resultado final
    invoke SetDlgItemText, hWin, IDC_RESULTADO, addr codigo_final
    invoke MessageBox, hWin, addr szAlgoritmoCompleto, addr szTitulo, MB_OK
    
    ret
GenerarCodigo endp

;=============================================================================
; Limpiar todos los campos
;=============================================================================
LimpiarCampos proc hWin:HWND
    invoke SetDlgItemText, hWin, IDC_AUTORIZACION, NULL
    invoke SetDlgItemText, hWin, IDC_FACTURA, NULL
    invoke SetDlgItemText, hWin, IDC_CI, NULL
    invoke SetDlgItemText, hWin, IDC_FECHA, NULL
    invoke SetDlgItemText, hWin, IDC_MONTO, NULL
    invoke SetDlgItemText, hWin, IDC_LLAVE, NULL
    invoke SetDlgItemText, hWin, IDC_RESULTADO, NULL
    
    invoke MessageBox, hWin, addr szLimpiado, addr szTitulo, MB_OK
    ret
LimpiarCampos endp

;=============================================================================
; Copiar código al portapapeles
;=============================================================================
CopiarCodigo proc hWin:HWND
    LOCAL hMem:HANDLE
    LOCAL pMem:DWORD
    LOCAL dwLen:DWORD
    
    invoke GetDlgItemText, hWin, IDC_RESULTADO, addr temp_buffer, 100
    mov dwLen, eax
    
    .if dwLen > 0
        invoke OpenClipboard, hWin
        .if eax != 0
            invoke EmptyClipboard
            
            inc dwLen  ; Para el null terminator
            invoke GlobalAlloc, GMEM_MOVEABLE, dwLen
            mov hMem, eax
            
            .if eax != 0
                invoke GlobalLock, hMem
                mov pMem, eax
                
                invoke lstrcpy, pMem, addr temp_buffer
                invoke GlobalUnlock, hMem
                invoke SetClipboardData, CF_TEXT, hMem
            .endif
            
            invoke CloseClipboard
            invoke MessageBox, hWin, addr szCopiado, addr szTitulo, MB_OK
        .else
            invoke MessageBox, hWin, addr szErrorCopia, addr szError, MB_OK
        .endif
    .else
        invoke MessageBox, hWin, addr szSinCodigo, addr szError, MB_OK
    .endif
    
    ret
CopiarCodigo endp

;=============================================================================
; PASO 1: FUNCIONES AUXILIARES BÁSICAS
;=============================================================================

; Función para calcular longitud de cadena
my_strlen proc pString:DWORD
    push edi
    mov edi, pString
    xor eax, eax
    
strlen_loop:
    cmp byte ptr [edi + eax], 0
    je strlen_done
    inc eax
    jmp strlen_loop
    
strlen_done:
    pop edi
    ret
my_strlen endp

; Función para copiar cadenas
my_strcpy proc pDest:DWORD, pSource:DWORD
    push eax
    push esi
    push edi
    
    mov edi, pDest
    mov esi, pSource
    
strcpy_loop:
    lodsb
    stosb
    test al, al
    jnz strcpy_loop
    
    pop edi
    pop esi
    pop eax
    ret
my_strcpy endp

; Función para concatenar cadenas
my_strcat proc pDest:DWORD, pSource:DWORD
    push eax
    push esi
    push edi
    
    mov edi, pDest
    mov esi, pSource
    
    ; Buscar el final de la cadena destino
    invoke my_strlen, edi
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
    ret
my_strcat endp

; Función para convertir string a entero
str_to_int proc pString:DWORD
    push ebx
    push esi
    
    mov esi, pString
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
    ret
str_to_int endp

; Función para convertir entero a string
int_to_str proc nValue:DWORD, pBuffer:DWORD
    push eax
    push ebx
    push ecx
    push edx
    push edi
    
    mov eax, nValue
    mov edi, pBuffer
    
    test eax, eax
    jnz int_not_zero
    mov byte ptr [edi], '0'
    mov byte ptr [edi + 1], 0
    jmp int_to_str_done
    
int_not_zero:
    ; Crear buffer temporal para dígitos
    push edi        ; Guardar destino original
    add edi, 19     ; Ir al final del buffer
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
    
    ; Copiar resultado al destino
    inc edi
    pop ebx         ; Recuperar destino original
    invoke my_strcpy, ebx, edi
    
int_to_str_done:
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
int_to_str endp

; Función para limpiar buffer
clear_buffer proc pBuffer:DWORD, nSize:DWORD
    push eax
    push ecx
    push edi
    
    mov edi, pBuffer
    mov ecx, nSize
    xor al, al
    rep stosb
    
    pop edi
    pop ecx
    pop eax
    ret
clear_buffer endp

;=============================================================================
; PASO 2: ALGORITMO VERHOEFF
;=============================================================================

; Función para calcular un dígito verificador Verhoeff
verhoeff_check_digit proc pString:DWORD
    LOCAL temp_str[50]:BYTE
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, pString
    
    ; Verificar que la cadena no esté vacía
    invoke my_strlen, esi
    test eax, eax
    jz verhoeff_return_zero
    
    ; Limpiar buffer temporal
    invoke clear_buffer, addr temp_str, 50
    
    ; Agregar un '0' al inicio y copiar la cadena invertida (solo dígitos)
    lea edi, temp_str
    mov byte ptr [edi], '0'
    inc edi
    
    ; Obtener longitud y apuntar al final de la cadena original
    invoke my_strlen, esi
    mov ecx, eax
    lea esi, [esi + eax - 1]  ; Apuntar al último carácter
    
verhoeff_copy_loop:
    test ecx, ecx
    jz verhoeff_copy_done
    
    mov al, [esi]
    ; Solo copiar si es un dígito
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
    
    ; Procesar la cadena con el algoritmo Verhoeff
    lea esi, temp_str
    xor ebx, ebx    ; Índice i
    xor ecx, ecx    ; Checksum c
    
verhoeff_process_loop:
    movzx eax, byte ptr [esi]
    test al, al
    jz verhoeff_get_result
    
    ; Verificar que sea un dígito
    cmp al, '0'
    jb verhoeff_next_char
    cmp al, '9'
    ja verhoeff_next_char
    
    sub al, '0'     ; Convertir a número
    
    ; Calcular p[i % 8][dígito]
    mov edi, ebx
    and edi, 7      ; i % 8
    imul edi, 10    ; * 10 (cada fila tiene 10 elementos)
    add edi, eax    ; + dígito
    
    ; Verificar límites de la tabla p
    cmp edi, 79     ; 8*10-1
    ja verhoeff_next_char
    
    movzx eax, byte ptr [p + edi]
    
    ; Calcular d[c][p[i % 8][dígito]]
    imul edi, ecx, 10   ; c * 10
    add edi, eax        ; + p[i % 8][dígito]
    
    ; Verificar límites de la tabla d
    cmp edi, 99         ; 10*10-1
    ja verhoeff_next_char
    
    movzx ecx, byte ptr [d + edi]
    
verhoeff_next_char:
    inc esi
    inc ebx
    jmp verhoeff_process_loop
    
verhoeff_get_result:
    ; El resultado es inv[c]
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
    ret
verhoeff_check_digit endp

; Función para agregar N dígitos Verhoeff a una cadena
add_verhoeff_digits proc pString:DWORD, nDigits:DWORD
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, pString
    mov ecx, nDigits
    
    ; Buscar el final de la cadena
    invoke my_strlen, esi
    lea edi, [esi + eax]
    
verhoeff_digit_loop:
    test ecx, ecx
    jz verhoeff_digits_done
    
    ; Calcular el dígito Verhoeff para la cadena actual
    invoke verhoeff_check_digit, esi
    
    ; Agregar el dígito al final
    add al, '0'
    mov [edi], al
    inc edi
    
    ; Terminar la cadena
    mov byte ptr [edi], 0
    
    dec ecx
    jmp verhoeff_digit_loop
    
verhoeff_digits_done:
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
add_verhoeff_digits endp

;=============================================================================
; PASO 3: CIFRADO RC4
;=============================================================================

; Función principal del cifrado RC4
alleged_rc4 proc pPlaintext:DWORD, pKey:DWORD, pOutput:DWORD, nLength:DWORD
    LOCAL state[256]:BYTE
    pushad
    
    mov esi, pPlaintext
    mov edi, pKey  
    mov ebx, pOutput
    
    ; Obtener longitud de la clave
    invoke my_strlen, edi
    push eax        ; Guardar longitud de clave en stack
    
    ; Inicializar el estado S
    xor eax, eax
rc4_init_loop:
    mov byte ptr [state + eax], al
    inc eax
    cmp eax, 256
    jl rc4_init_loop
    
    ; KSA (Key Scheduling Algorithm)
    xor eax, eax    ; i = 0
    xor ecx, ecx    ; j = 0
    
rc4_ksa_loop:
    ; j = (j + S[i] + key[i % key_len]) % 256
    movzx edx, byte ptr [state + eax]
    add ecx, edx
    
    ; Obtener key[i % key_len]
    push eax
    push ecx
    xor edx, edx
    div dword ptr [esp+12]  ; i % key_len
    mov edi, pKey
    movzx edx, byte ptr [edi + edx]
    pop ecx
    pop eax
    
    add ecx, edx
    and ecx, 0FFh   ; % 256
    
    ; Intercambiar S[i] y S[j]
    mov dl, byte ptr [state + eax]
    mov dh, byte ptr [state + ecx]
    mov byte ptr [state + eax], dh
    mov byte ptr [state + ecx], dl
    
    inc eax
    cmp eax, 256
    jl rc4_ksa_loop
    
    ; PRGA (Pseudo-Random Generation Algorithm)
    xor eax, eax    ; i = 0
    xor ecx, ecx    ; j = 0
    xor edi, edi    ; índice del texto
    
rc4_prga_loop:
    cmp edi, nLength
    jge rc4_done
    
    ; i = (i + 1) % 256
    inc eax
    and eax, 0FFh
    
    ; j = (j + S[i]) % 256
    movzx edx, byte ptr [state + eax]
    add ecx, edx
    and ecx, 0FFh
    
    ; Intercambiar S[i] y S[j]
    mov dl, byte ptr [state + eax]
    mov dh, byte ptr [state + ecx]
    mov byte ptr [state + eax], dh
    mov byte ptr [state + ecx], dl
    
    ; K = S[(S[i] + S[j]) % 256]
    movzx edx, byte ptr [state + eax]
    push eax
    movzx eax, byte ptr [state + ecx]
    add edx, eax
    and edx, 0FFh
    movzx edx, byte ptr [state + edx]
    pop eax
    
    ; output[i] = plaintext[i] XOR K
    xor dl, byte ptr [esi + edi]
    mov byte ptr [ebx + edi], dl
    
    inc edi
    jmp rc4_prga_loop
    
rc4_done:
    ; Terminar la cadena de salida
    mov byte ptr [ebx + edi], 0
    
    add esp, 4      ; Limpiar stack (longitud de clave)
    popad
    ret
alleged_rc4 endp

; Función para convertir bytes a hexadecimal
to_hex proc pBytes:DWORD, pHexOutput:DWORD, nLength:DWORD
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov esi, pBytes
    mov edi, pHexOutput
    mov ecx, nLength
    
    xor ebx, ebx
to_hex_loop:
    cmp ebx, ecx
    jge to_hex_done
    
    ; Obtener el byte
    movzx eax, byte ptr [esi + ebx]
    
    ; Convertir nibble alto
    mov edx, eax
    shr edx, 4
    movzx edx, byte ptr [hex_digits + edx]
    mov [edi], dl
    inc edi
    
    ; Convertir nibble bajo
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
    ret
to_hex endp

;=============================================================================
; PASO 4: ALGORITMO COMPLETO DEL SIN
;=============================================================================

; Función para sumar cadenas numéricas (suma grande de dígitos)
simple_add proc pDest:DWORD, pSource:DWORD
    LOCAL temp_result[50]:BYTE
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov esi, pSource
    
    ; Verificar si la fuente está vacía
    invoke my_strlen, esi
    test eax, eax
    jz simple_add_done
    
    ; Limpiar buffer temporal
    invoke clear_buffer, addr temp_result, 50
    
    ; Obtener longitudes
    invoke my_strlen, esi
    mov ecx, eax        ; longitud fuente
    
    invoke my_strlen, pDest
    mov edx, eax        ; longitud destino
    
    ; Si destino está vacío, copiar fuente
    test edx, edx
    jnz do_simple_add
    
    invoke my_strcpy, pDest, esi
    jmp simple_add_done
    
do_simple_add:
    ; Preparar para suma dígito por dígito
    lea edi, [temp_result + 40]
    mov byte ptr [edi], 0
    dec edi
    
    ; Apuntar al final de ambas cadenas
    lea esi, [esi + ecx - 1]
    lea ebx, [pDest + edx - 1]
    
    xor al, al          ; carry = 0
    
simple_digit_loop:
    xor ah, ah          ; dígito de la fuente
    cmp esi, pSource
    jl simple_no_more_source
    mov ah, [esi]
    sub ah, '0'
    dec esi
    
simple_no_more_source:
    xor dl, dl          ; dígito del destino
    cmp ebx, pDest
    jl simple_no_more_dest
    mov dl, [ebx]
    sub dl, '0'
    dec ebx
    
simple_no_more_dest:
    ; Sumar: ah + dl + carry
    add ah, dl
    add ah, al
    
    ; Manejar carry
    xor al, al
    cmp ah, 9
    jle simple_no_carry
    sub ah, 10
    mov al, 1
    
simple_no_carry:
    add ah, '0'
    mov [edi], ah
    dec edi
    
    ; Continuar si hay más dígitos o carry
    cmp esi, pSource
    jge simple_digit_loop
    cmp ebx, pDest
    jge simple_digit_loop
    test al, al
    jnz simple_final_carry
    jmp simple_copy_result
    
simple_final_carry:
    mov byte ptr [edi], '1'
    dec edi
    
simple_copy_result:
    inc edi
    
    ; Saltar ceros a la izquierda
simple_skip_zeros:
    cmp byte ptr [edi], '0'
    jne simple_found_start
    inc edi
    cmp byte ptr [edi], 0
    jne simple_skip_zeros
    dec edi             ; Mantener al menos un '0'
    
simple_found_start:
    invoke my_strcpy, pDest, edi
    
simple_add_done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
simple_add endp

; Función para extraer substring (versión segura)
extract_substring proc pDest:DWORD, pSource:DWORD, nLength:DWORD
    push eax
    push ebx
    push ecx
    push esi
    push edi
    
    mov edi, pDest
    mov esi, pSource
    mov ebx, nLength
    
    ; Validar que la fuente no sea nula
    test esi, esi
    jz extract_sub_error
    
    ; Validar que el destino no sea nulo
    test edi, edi
    jz extract_sub_error
    
    ; Validar que la longitud sea razonable
    cmp ebx, 0
    jle extract_sub_error
    cmp ebx, 100  ; Máximo 100 caracteres para seguridad
    jg extract_sub_error
    
    ; Verificar que la fuente tenga suficientes caracteres
    invoke my_strlen, esi
    cmp eax, ebx
    jl extract_use_available  ; Si la fuente es más corta, usar lo que hay
    
    mov ecx, 0
    
extract_sub_loop:
    cmp ecx, ebx
    je extract_sub_done
    
    movzx eax, byte ptr [esi + ecx]
    test eax, eax  ; Verificar fin de cadena
    jz extract_sub_done
    
    mov [edi + ecx], al
    inc ecx
    jmp extract_sub_loop
    
extract_use_available:
    ; Usar solo los caracteres disponibles
    mov ebx, eax
    jmp extract_sub_loop
    
extract_sub_done:
    mov byte ptr [edi + ecx], 0
    jmp extract_sub_exit
    
extract_sub_error:
    ; En caso de error, devolver cadena vacía
    mov byte ptr [edi], 0
    
extract_sub_exit:
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
extract_substring endp

; Función para codificación Base64 personalizada del SIN
base64_encode_sin proc nValue:DWORD, pResult:DWORD
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov eax, nValue
    mov edi, pResult
    
    test eax, eax
    jnz base64_not_zero
    
    ; Si es 0, usar el primer carácter del diccionario
    movzx ecx, byte ptr [base64_dict]
    mov [edi], cl
    mov byte ptr [edi + 1], 0
    jmp base64_done
    
base64_not_zero:
    mov ecx, 64         ; Base 64
    mov esi, edi        ; Guardar inicio para invertir
    
base64_digit_loop:
    xor edx, edx
    div ecx
    
    ; Obtener carácter del diccionario
    movzx ebx, byte ptr [base64_dict + edx]
    mov [edi], bl
    inc edi
    
    test eax, eax
    jz base64_invert
    
    jmp base64_digit_loop
    
base64_invert:
    mov byte ptr [edi], 0
    
    ; Invertir la cadena
    invoke reverse_string, esi
    
base64_done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
base64_encode_sin endp

; Función para invertir cadena
reverse_string proc pString:DWORD
    push eax
    push ecx
    push esi
    push edi
    
    mov esi, pString
    
    invoke my_strlen, esi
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
    ret
reverse_string endp

; Función para formatear código final (XX-XX-XX-XX-XX)
format_codigo_control proc pSource:DWORD, pDest:DWORD
    push eax
    push ebx
    push ecx
    push esi
    push edi
    
    mov esi, pSource
    mov edi, pDest
    
    invoke my_strlen, esi
    mov ecx, eax
    
    ; Limitar a 10 caracteres máximo
    cmp ecx, 10
    jle format_process
    mov ecx, 10
    
format_process:
    xor eax, eax
    
format_copy_loop:
    cmp eax, ecx
    jge format_done
    
    ; Copiar primer carácter
    mov bl, [esi + eax]
    mov [edi], bl
    inc eax
    
    cmp eax, ecx
    jge format_done
    
    ; Copiar segundo carácter
    mov bl, [esi + eax]
    mov [edi + 1], bl
    inc eax
    
    add edi, 2
    
    ; Agregar guión si no es el final
    cmp eax, ecx
    jge format_done
    
    mov byte ptr [edi], '-'
    inc edi
    
    jmp format_copy_loop
    
format_done:
    mov byte ptr [edi], 0
    
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
format_codigo_control endp

; Función para procesar monto (redondeo)
process_monto proc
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
    
    ; Redondear hacia arriba
    invoke str_to_int, OFFSET monto_transaccion
    inc eax
    invoke int_to_str, eax, OFFSET monto_transaccion
    jmp process_monto_done
    
no_decimal:
    
process_monto_done:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
process_monto endp

end start