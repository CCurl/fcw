format PE console
include 'win32ax.inc'

;=============================================
section '.code' code readable executable
;=============================================
start:
	LEA  EBP, [rstk]
	LEA  EDI, [locs]
	CALL F33
	JMP  F1

;================== MACROS ===================
; Move the return addr to the [EBP] stack
macro RETtoEBP {
    ADD  EBP, 4
    POP  DWORD [EBP]
}
;-----------------------------------------------
; Return from the [EBP] stack
macro RETfromEBP {
    PUSH DWORD [EBP]
    SUB  EBP, 4
    RET
}
;================== library ==================
F1: ; bye
	PUSH 0
	CALL [ExitProcess]
;---------------------------------------------
F2: ; emit
	RETtoEBP
	PUSH ECX
	MOV  [I36], EAX
	cinvoke printf, "%c", [I36]
	POP  ECX
	POP  EAX ; Drop TOS
	RETfromEBP
;=============================================
; ======= code =======
; -----------------------------------------------------
; Some Simple benchmarks
; -----------------------------------------------------
; ===== end-code =====

F3: ; @a
	RETtoEBP
	PUSH EAX
	MOV  EAX, ECX
	MOV  EAX, [EAX]
	RETfromEBP

F4: ; !a
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, ECX
	MOV  [EAX], EBX
	POP  EAX
	RETfromEBP

F5: ; @a+
	RETtoEBP
	CALL F3 ; @a
	PUSH EAX
	MOV  EAX, ECX
	ADD  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F6: ; !a+
	RETtoEBP
	CALL F4 ; !a
	PUSH EAX
	MOV  EAX, ECX
	ADD  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F7: ; @a-
	RETtoEBP
	CALL F3 ; @a
	PUSH EAX
	MOV  EAX, ECX
	SUB  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F8: ; !a-
	RETtoEBP
	CALL F4 ; !a
	PUSH EAX
	MOV  EAX, ECX
	SUB  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F9: ; c@a
	RETtoEBP
	PUSH EAX
	MOV  EAX, ECX
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	RETfromEBP

F10: ; c!a
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, ECX
	MOV  [EAX], BL
	POP  EAX
	RETfromEBP

F11: ; c@a+
	RETtoEBP
	CALL F9 ; c@a
	INC  ECX
	RETfromEBP

F12: ; c!a+
	RETtoEBP
	CALL F10 ; c!a
	INC  ECX
	RETfromEBP

F13: ; c@a-
	RETtoEBP
	CALL F9 ; c@a
	DEC  ECX
	RETfromEBP

F14: ; c!a-
	RETtoEBP
	CALL F10 ; c!a
	DEC  ECX
	RETfromEBP

F15: ; +L
	RETtoEBP
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, ECX
	MOV  [EDI+0], EAX
	POP  EAX
	RETfromEBP

F16: ; -L
	RETtoEBP
	PUSH EAX
	MOV  EAX, [EDI+0]
	MOV  ECX, EAX
	POP  EAX
	SUB  EDI, 24
	RETfromEBP

F17: ; ztype
	RETtoEBP
	CALL F15 ; +L
	MOV  ECX, EAX
	POP  EAX
Tgt18:
	CALL F11 ; c@a+
	TEST EAX, EAX
	JNZ  Tgt19
	POP  EAX
	CALL F16 ; -L
	RETfromEBP
Tgt19:
	CALL F2 ; emit
	JMP  Tgt18
	RETfromEBP

F20: ; cr
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	CALL F2 ; emit
	RETfromEBP

F21: ; space
	RETtoEBP
	PUSH EAX
	MOV  EAX, 32
	CALL F2 ; emit
	RETfromEBP

F22: ; negate
	RETtoEBP
	PUSH EAX
	MOV  EAX, 0
	XCHG EAX, [ESP]
	MOV  EBX, EAX
	POP  EAX
	SUB  EAX, EBX
	RETfromEBP

F26: ; (.)
	RETtoEBP
	CALL F15 ; +L
	PUSH EAX
	LEA  EAX, [I25] ; #n
	MOV  ECX, EAX
	MOV  EAX, 0
	PUSH EAX
	CALL F14 ; c!a-
	CALL F14 ; c!a-
	PUSH EAX
	MOV  EBX, EAX
	MOV  EAX, 0
	CMP  EBX, EAX
	MOV  EAX, 0
	JGE  @F
	DEC  EAX
@@:
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt27
	PUSH EAX
	MOV  EAX, 1
	MOV  EBX, EAX
	LEA  EAX, [I25] ; #n
	MOV  [EAX], BL
	POP  EAX
	CALL F22 ; negate
Tgt27:
Tgt28:
	MOV  EBX, EAX
	MOV  EAX, [I23]
	XCHG EAX, EBX
	CDQ
	IDIV EBX
	PUSH EDX
	XCHG EAX, [ESP]
	ADD  EAX, 48
	PUSH EAX
	MOV  EBX, EAX
	MOV  EAX, 57
	CMP  EBX, EAX
	MOV  EAX, 0
	JLE  @F
	DEC  EAX
@@:
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt29
	ADD  EAX, 7
Tgt29:
	CALL F14 ; c!a-
	TEST EAX, EAX
	JNZ  Tgt28
	POP  EAX
	PUSH EAX
	MOVZX EAX, BYTE [I25]
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt30
	PUSH EAX
	MOV  EAX, 45
	CALL F14 ; c!a-
Tgt30:
	PUSH EAX
	MOV  EAX, ECX
	INC  EAX
	CALL F17 ; ztype
	CALL F16 ; -L
	RETfromEBP

F31: ; .
	RETtoEBP
	CALL F26 ; (.)
	CALL F21 ; space
	RETfromEBP

F32: ; Mil
	RETtoEBP
	PUSH EAX
	MOV  EAX, 1000
	MOV  EBX, EAX
	IMUL EAX, EBX
	POP  EBX
	IMUL EAX, EBX
	RETfromEBP

F33: ; main
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	MOV  [I23], EAX
	MOV  EAX, 115
	CALL F2 ; emit
	PUSH EAX
	MOV  EAX, 999
	CALL F32 ; Mil
	PUSH EAX
	CALL F26 ; (.)
Tgt34:
	DEC  EAX
	JNZ  Tgt34
	PUSH EAX
	MOV  EAX, 101
	CALL F2 ; emit
	CALL F20 ; cr
	PUSH EAX
	LEA  EAX, [S35]
	CALL F17 ; ztype
	CALL F20 ; cr
	CALL F1 ; bye
	RETfromEBP

;================= data ====================
section '.data' data readable writeable
;---------------------------------------------

; code: 10000 entries, 212 used
; heap: 5000 bytes, 144 used
; symbols: 1000 entries, 36 used
S35      db "bye", 0
I23      rd   1 ; base
I24      rd   3 ; buf
I25      rd   1 ; #n
I36      rd   1 ; pv
rstk     rd 256
locs     rd 500

;=============================================
section '.idata' import data readable
;---------------------------------------------
library msvcrt, 'msvcrt.dll', kernel32, 'kernel32.dll'
import msvcrt, printf,'printf', getch,'_getch'
import kernel32, ExitProcess,'ExitProcess'
