format PE console
include 'win32ax.inc'

;=============================================
section '.code' code readable executable
;=============================================
start:
	LEA  EBP, [rstk]
	LEA  EDI, [locs]
	CALL F34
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
	MOV  [I37], EAX
	cinvoke printf, "%c", [I37]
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
	MOV  EAX, [A]
	MOV  EAX, [EAX]
	RETfromEBP

F4: ; !a
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, [A]
	MOV  [EAX], EBX
	POP  EAX
	RETfromEBP

F5: ; @a+
	RETtoEBP
	CALL F3 ; @a
	PUSH EAX
	MOV  EAX, [A]
	ADD  EAX, 4
	MOV  [A], EAX
	POP  EAX
	RETfromEBP

F6: ; !a+
	RETtoEBP
	CALL F4 ; !a
	PUSH EAX
	MOV  EAX, [A]
	ADD  EAX, 4
	MOV  [A], EAX
	POP  EAX
	RETfromEBP

F7: ; @a-
	RETtoEBP
	CALL F3 ; @a
	PUSH EAX
	MOV  EAX, [A]
	SUB  EAX, 4
	MOV  [A], EAX
	POP  EAX
	RETfromEBP

F8: ; !a-
	RETtoEBP
	CALL F4 ; !a
	PUSH EAX
	MOV  EAX, [A]
	SUB  EAX, 4
	MOV  [A], EAX
	POP  EAX
	RETfromEBP

F9: ; c@a
	RETtoEBP
	PUSH EAX
	MOV  EAX, [A]
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	RETfromEBP

F10: ; c!a
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, [A]
	MOV  [EAX], BL
	POP  EAX
	RETfromEBP

F11: ; c@a+
	RETtoEBP
	CALL F9 ; c@a
	INC  [A]
	RETfromEBP

F12: ; c!a+
	RETtoEBP
	CALL F10 ; c!a
	INC  [A]
	RETfromEBP

F13: ; c@a-
	RETtoEBP
	CALL F9 ; c@a
	DEC  [A]
	RETfromEBP

F14: ; c!a-
	RETtoEBP
	CALL F10 ; c!a
	DEC  [A]
	RETfromEBP

F15: ; +L
	RETtoEBP
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, [A]
	MOV  EBX, EAX
	LEA  EAX, [EDI+0]
	MOV  [EAX], EBX
	POP  EAX
	RETfromEBP

F16: ; -L
	RETtoEBP
	PUSH EAX
	LEA  EAX, [EDI+0]
	MOV  EAX, [EAX]
	MOV  [A], EAX
	POP  EAX
	SUB  EDI, 24
	RETfromEBP

F17: ; 0=
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, 0
	CMP  EBX, EAX
	MOV  EAX, 0
	JNZ  @F
	DEC  EAX
@@:
	RETfromEBP

F18: ; ztype
	RETtoEBP
	CALL F15 ; +L
	MOV  [A], EAX
	POP  EAX
Tgt19:
	CALL F11 ; c@a+
	PUSH EAX
	CALL F17 ; 0=
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt20
	POP  EAX
	CALL F16 ; -L
	RETfromEBP
Tgt20:
	CALL F2 ; emit
	JMP  Tgt19
	RETfromEBP

F21: ; cr
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	CALL F2 ; emit
	RETfromEBP

F22: ; space
	RETtoEBP
	PUSH EAX
	MOV  EAX, 32
	CALL F2 ; emit
	RETfromEBP

F23: ; negate
	RETtoEBP
	PUSH EAX
	MOV  EAX, 0
	XCHG EAX, [ESP]
	MOV  EBX, EAX
	POP  EAX
	SUB  EAX, EBX
	RETfromEBP

F27: ; (.)
	RETtoEBP
	CALL F15 ; +L
	PUSH EAX
	LEA  EAX, [I26] ; #n
	MOV  [A], EAX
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
	JZ   Tgt28
	PUSH EAX
	MOV  EAX, 1
	MOV  EBX, EAX
	LEA  EAX, [I26] ; #n
	MOV  [EAX], BL
	POP  EAX
	CALL F23 ; negate
Tgt28:
Tgt29:
	MOV  EBX, EAX
	MOV  EAX, [I24]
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
	JZ   Tgt30
	ADD  EAX, 7
Tgt30:
	CALL F14 ; c!a-
	TEST EAX, EAX
	JNZ  Tgt29
	POP  EAX
	PUSH EAX
	LEA  EAX, [I26] ; #n
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt31
	PUSH EAX
	MOV  EAX, 45
	CALL F14 ; c!a-
Tgt31:
	PUSH EAX
	MOV  EAX, [A]
	INC  EAX
	CALL F18 ; ztype
	CALL F16 ; -L
	RETfromEBP

F32: ; .
	RETtoEBP
	CALL F27 ; (.)
	CALL F22 ; space
	RETfromEBP

F33: ; Mil
	RETtoEBP
	PUSH EAX
	MOV  EAX, 1000
	MOV  EBX, EAX
	IMUL EAX, EBX
	POP  EBX
	IMUL EAX, EBX
	RETfromEBP

F34: ; main
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	MOV  [I24], EAX
	MOV  EAX, 115
	CALL F2 ; emit
	PUSH EAX
	MOV  EAX, 999
	CALL F33 ; Mil
	PUSH EAX
	CALL F27 ; (.)
Tgt35:
	DEC  EAX
	JNZ  Tgt35
	PUSH EAX
	MOV  EAX, 101
	CALL F2 ; emit
	CALL F21 ; cr
	PUSH EAX
	LEA  EAX, [S36]
	CALL F18 ; ztype
	CALL F21 ; cr
	CALL F1 ; bye
	RETfromEBP

;================= data ====================
section '.data' data readable writeable
;---------------------------------------------

; code: 10000 entries, 224 used
; heap: 5000 bytes, 144 used
; symbols: 1000 entries, 37 used
S36      db "bye", 0
I24      rd   1 ; base
I25      rd   3 ; buf
I26      rd   1 ; #n
I37      rd   1 ; pv
A        rd   1
rstk     rd 256
locs     rd 500

;=============================================
section '.idata' import data readable
;---------------------------------------------
library msvcrt, 'msvcrt.dll', kernel32, 'kernel32.dll'
import msvcrt, printf,'printf', getch,'_getch'
import kernel32, ExitProcess,'ExitProcess'
