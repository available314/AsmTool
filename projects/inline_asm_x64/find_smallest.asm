; find_smallest.asm - Find smallest element in array
; For x86_64 Linux (System V ABI)
; Arguments: rdi = array pointer, rsi = count
; Returns: eax = smallest value

section .text
    global find_smallest

find_smallest:
    push rbp
    mov rbp, rsp
    push rbx

    mov r8, rdi                  ; r8 = array pointer
    mov r9d, esi                 ; r9d = count
    mov eax, [r8]                ; eax = first element (initial smallest)

    test r9d, r9d                ; Check if count is zero
    jle .end_loop

.loop_start:
    cmp r9d, 0                   ; Check if count <= 0
    jle .end_loop

    add r8, 4                    ; Move pointer to next integer (4 bytes)
    sub r9d, 1                   ; Decrement count

    mov ecx, [r8 - 4]            ; Get current element
    cmp ecx, eax                 ; Compare with current minimum
    jge .loop_start              ; If current >= min, continue

    mov eax, ecx                 ; New minimum found

    jmp .loop_start

.end_loop:
    pop rbx
    pop rbp
    ret
