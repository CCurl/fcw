format PE console
include 'win32ax.inc'

;=============================================
section '.code' code readable executable
;=============================================
start:
	LEA  EBP, [rstk]
	LEA  EDI, [locs]
	CALL F61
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
	MOV  [I63], EAX
	cinvoke printf, "%c", [I63]
	POP  ECX
	POP  EAX ; Drop TOS
	RETfromEBP
;=============================================

F4: ; @a
	RETtoEBP
	PUSH EAX
	MOV  EAX, ECX
	MOV  EAX, [EAX]
	RETfromEBP

F5: ; !a
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, ECX
	MOV  [EAX], EBX
	POP  EAX
	RETfromEBP

F6: ; @a+
	RETtoEBP
	CALL F4 ; @a
	PUSH EAX
	MOV  EAX, ECX
	ADD  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F7: ; !a+
	RETtoEBP
	CALL F5 ; !a
	PUSH EAX
	MOV  EAX, ECX
	ADD  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F8: ; @a-
	RETtoEBP
	CALL F4 ; @a
	PUSH EAX
	MOV  EAX, ECX
	SUB  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F9: ; !a-
	RETtoEBP
	CALL F5 ; !a
	PUSH EAX
	MOV  EAX, ECX
	SUB  EAX, 4
	MOV  ECX, EAX
	POP  EAX
	RETfromEBP

F10: ; c@a
	RETtoEBP
	PUSH EAX
	MOV  EAX, ECX
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	RETfromEBP

F11: ; c!a
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, ECX
	MOV  [EAX], BL
	POP  EAX
	RETfromEBP

F12: ; c@a+
	RETtoEBP
	CALL F10 ; c@a
	INC  ECX
	RETfromEBP

F13: ; c!a+
	RETtoEBP
	CALL F11 ; c!a
	INC  ECX
	RETfromEBP

F14: ; c@a-
	RETtoEBP
	CALL F10 ; c@a
	DEC  ECX
	RETfromEBP

F15: ; c!a-
	RETtoEBP
	CALL F11 ; c!a
	DEC  ECX
	RETfromEBP

F16: ; +L
	RETtoEBP
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, ECX
	MOV  [EDI+0], EAX
	POP  EAX
	RETfromEBP

F17: ; -L
	RETtoEBP
	PUSH EAX
	MOV  EAX, [EDI+0]
	MOV  ECX, EAX
	POP  EAX
	SUB  EDI, 24
	RETfromEBP

F18: ; ztype
	RETtoEBP
	CALL F16 ; +L
	MOV  ECX, EAX
	POP  EAX
Tgt19:
	CALL F12 ; c@a+
	TEST EAX, EAX
	JNZ  Tgt20
	POP  EAX
	CALL F17 ; -L
	RETfromEBP
Tgt20:
	CALL F2 ; emit
	JMP  Tgt19
	RETfromEBP

F21: ; Mil
	RETtoEBP
	PUSH EAX
	MOV  EAX, 1000
	MOV  EBX, EAX
	IMUL EAX, EBX
	POP  EBX
	IMUL EAX, EBX
	RETfromEBP

F22: ; cr
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	CALL F2 ; emit
	RETfromEBP

F23: ; space
	RETtoEBP
	PUSH EAX
	MOV  EAX, 32
	CALL F2 ; emit
	RETfromEBP

F24: ; negate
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
	CALL F16 ; +L
	PUSH EAX
	LEA  EAX, [I26] ; #n
	MOV  ECX, EAX
	MOV  EAX, 0
	PUSH EAX
	CALL F15 ; c!a-
	CALL F15 ; c!a-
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
	CALL F24 ; negate
Tgt28:
Tgt29:
	MOV  EBX, EAX
	MOV  EAX, [I3]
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
	CALL F15 ; c!a-
	TEST EAX, EAX
	JNZ  Tgt29
	POP  EAX
	PUSH EAX
	MOVZX EAX, BYTE [I26]
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt31
	PUSH EAX
	MOV  EAX, 45
	CALL F15 ; c!a-
Tgt31:
	PUSH EAX
	MOV  EAX, ECX
	INC  EAX
	CALL F18 ; ztype
	CALL F17 ; -L
	RETfromEBP

F32: ; .
	RETtoEBP
	CALL F27 ; (.)
	CALL F23 ; space
	RETfromEBP

F33: ; strlen
	RETtoEBP
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, ECX
	MOV  [EDI+0], EAX
	POP  EAX
	MOV  ECX, EAX
	MOV  EAX, 0
Tgt34:
	INC  EAX
	PUSH EAX
	MOV  EAX, ECX
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	INC  ECX
	TEST EAX, EAX
	POP  EAX
	JNZ  Tgt34
	DEC  EAX
	PUSH EAX
	MOV  EAX, [EDI+0]
	MOV  ECX, EAX
	POP  EAX
	SUB  EDI, 24
	RETfromEBP

F36: ; x++
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I35]
	INC  EAX
	MOV  [I35], EAX
	POP  EAX
	RETfromEBP

F37: ; x--
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I35]
	DEC  EAX
	MOV  [I35], EAX
	POP  EAX
	RETfromEBP

F38: ; x+4
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I35]
	ADD  EAX, 4
	MOV  [I35], EAX
	POP  EAX
	RETfromEBP

F39: ; x-4
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I35]
	SUB  EAX, 4
	MOV  [I35], EAX
	POP  EAX
	RETfromEBP

F40: ; t0
	RETtoEBP
	CALL F22 ; cr
	PUSH EAX
	MOV  EAX, 116
	CALL F2 ; emit
	CALL F32 ; .
	RETfromEBP

F41: ; t1
	RETtoEBP
	PUSH EAX
	MOV  EAX, 1
	CALL F40 ; t0
	PUSH EAX
	LEA  EAX, [S42]
	CALL F18 ; ztype
	RETfromEBP

F43: ; t2
	RETtoEBP
	PUSH EAX
	MOV  EAX, 2
	CALL F40 ; t0
	PUSH EAX
	MOV  EAX, 1234
	PUSH EAX
	LEA  EAX, [S44]
	CALL F33 ; strlen
	CALL F32 ; .
	CALL F32 ; .
	RETfromEBP

F45: ; t4
	RETtoEBP
	PUSH EAX
	MOV  EAX, 4
	CALL F40 ; t0
	TEST EAX, EAX
	POP  EAX
	JNZ  Tgt46
	PUSH EAX
	MOV  EAX, 110
	CALL F2 ; emit
	RETfromEBP
Tgt46:
	PUSH EAX
	MOV  EAX, 121
	CALL F2 ; emit
	RETfromEBP

F47: ; t5
	RETtoEBP
	PUSH EAX
	MOV  EAX, 5
	CALL F40 ; t0
	PUSH EAX
	LEA  EAX, [I25] ; buf
	MOV  ECX, EAX
	MOV  EAX, 104
	CALL F13 ; c!a+
	PUSH EAX
	MOV  EAX, 105
	CALL F13 ; c!a+
	PUSH EAX
	MOV  EAX, 0
	CALL F11 ; c!a
	PUSH EAX
	LEA  EAX, [I25] ; buf
	CALL F18 ; ztype
	CALL F23 ; space
	RETfromEBP

F48: ; t6
	RETtoEBP
	PUSH EAX
	MOV  EAX, 6
	CALL F40 ; t0
	PUSH EAX
	MOV  EAX, 666
	PUSH EAX
	MOV  EAX, 222
	MOV  EBX, EAX
	MOV  EAX, 333
	MOV  ECX, EAX
	MOV  EAX, 444
	MOV  EDX, EAX
	POP  EAX
	CALL F32 ; .
	PUSH EAX
	LEA  EAX, [S49]
	CALL F18 ; ztype
	RETfromEBP

F50: ; t7
	RETtoEBP
	PUSH EAX
	MOV  EAX, 7
	CALL F40 ; t0
	PUSH EAX
	LEA  EAX, [S51]
	CALL F18 ; ztype
	RETfromEBP

F52: ; t8
	RETtoEBP
	PUSH EAX
	MOV  EAX, 8
	CALL F40 ; t0
	PUSH EAX
	MOV  EAX, 3344
	CALL F32 ; .
	PUSH EAX
	MOV  EAX, -3344
	CALL F32 ; .
	PUSH EAX
	MOV  EAX, 4660
	CALL F32 ; .
	PUSH EAX
	MOV  EAX, 1234
	MOV  DWORD [I3], 16
	CALL F32 ; .
	MOV  DWORD [I3], 10
	RETfromEBP

F53: ; t9
	RETtoEBP
	PUSH EAX
	MOV  EAX, 9
	CALL F40 ; t0
	PUSH EAX
	MOV  EAX, 999
	PUSH EAX
	MOV  EAX, 123
	MOV  EBX, EAX
	MOV  EAX, 100
	XCHG EAX, EBX
	CDQ
	IDIV EBX
	PUSH EDX
	CALL F32 ; .
	CALL F32 ; .
	CALL F32 ; .
	RETfromEBP

F54: ; t10
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	CALL F40 ; t0
	PUSH EAX
	MOV  EAX, 103
	MOV  EBX, EAX
	LEA  EAX, [I35] ; x
	MOV  [EAX], BL
	POP  EAX
	PUSH EAX
	MOVZX EAX, BYTE [I35]
	PUSH EAX
	CALL F32 ; .
	CALL F2 ; emit
	RETfromEBP

F55: ; t11
	RETtoEBP
	PUSH EAX
	MOV  EAX, 11
	CALL F40 ; t0
	PUSH EAX
	MOV  EAX, 115
	CALL F2 ; emit
	PUSH EAX
	MOV  EAX, 999
	CALL F21 ; Mil
	PUSH EAX
	CALL F27 ; (.)
Tgt56:
	DEC  EAX
	JNZ  Tgt56
	PUSH EAX
	MOV  EAX, 101
	CALL F2 ; emit
	RETfromEBP

F57: ; t12
	RETtoEBP
	PUSH EAX
	MOV  EAX, 12
	CALL F40 ; t0
	ADD  EDI, 24
	PUSH EAX
	LEA  EAX, [S58]
	MOV  [EDI+12], EAX
	POP  EAX
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, 17
	MOV  [EDI+12], EAX
	POP  EAX
	PUSH EAX
	MOV  EAX, [EDI+12]
	CALL F32 ; .
	SUB  EDI, 24
	PUSH EAX
	MOV  EAX, [EDI+12]
	CALL F18 ; ztype
	SUB  EDI, 24
	RETfromEBP

F59: ; t999
	RETtoEBP
	PUSH EAX
	LEA  EAX, [S60]
	CALL F18 ; ztype
	CALL F22 ; cr
	CALL F1 ; bye
	RETfromEBP

F61: ; main
	RETtoEBP
	MOV  DWORD [I3], 10
	CALL F41 ; t1
	CALL F43 ; t2
	PUSH EAX
	MOV  EAX, 0
	CALL F45 ; t4
	PUSH EAX
	MOV  EAX, 1
	CALL F45 ; t4
	CALL F47 ; t5
	CALL F48 ; t6
	CALL F50 ; t7
	CALL F52 ; t8
	CALL F53 ; t9
	CALL F54 ; t10
	CALL F55 ; t11
	CALL F57 ; t12
	CALL F22 ; cr
	CALL F59 ; t999
	CALL F22 ; cr
	PUSH EAX
	LEA  EAX, [S62]
	CALL F18 ; ztype
	RETfromEBP

;================= data ====================
section '.data' data readable writeable
;---------------------------------------------

; code: 10000 entries, 453 used
; heap: 5000 bytes, 76 used
; symbols: 1000 entries, 63 used
S42      db "hello world!", 0
S44      db "hello", 0
S49      db "(should print 666)", 0
S51      db "test ztype ...", 0
S58      db "-L3-", 0
S60      db "bye", 0
S62      db "still here? s", 0
I3       rd   1 ; base
I25      rd   3 ; buf
I26      rd   1 ; #n
I35      rd   1 ; x
I63      rd   1 ; pv
rstk     rd 256
locs     rd 500

;=============================================
section '.idata' import data readable
;---------------------------------------------
library msvcrt, 'msvcrt.dll', kernel32, 'kernel32.dll'
import msvcrt, printf,'printf', getch,'_getch'
import kernel32, ExitProcess,'ExitProcess'
