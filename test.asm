format PE console
include 'win32ax.inc'

;=============================================
section '.code' code readable executable
;=============================================
start:
	LEA  EBP, [rstk]
	LEA  EDI, [locs]
	CALL F62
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
	MOV  [I64], EAX
	cinvoke printf, "%c", [I64]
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
	MOV  EBX, EAX
	LEA  EAX, [EDI+0]
	MOV  [EAX], EBX
	POP  EAX
	RETfromEBP

F17: ; -L
	RETtoEBP
	PUSH EAX
	LEA  EAX, [EDI+0]
	MOV  EAX, [EAX]
	MOV  ECX, EAX
	POP  EAX
	SUB  EDI, 24
	RETfromEBP

F18: ; 0=
	RETtoEBP
	MOV  EBX, EAX
	MOV  EAX, 0
	CMP  EBX, EAX
	MOV  EAX, 0
	JNZ  @F
	DEC  EAX
@@:
	RETfromEBP

F19: ; ztype
	RETtoEBP
	CALL F16 ; +L
	MOV  ECX, EAX
	POP  EAX
Tgt20:
	CALL F12 ; c@a+
	PUSH EAX
	CALL F18 ; 0=
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt21
	POP  EAX
	CALL F17 ; -L
	RETfromEBP
Tgt21:
	CALL F2 ; emit
	JMP  Tgt20
	RETfromEBP

F22: ; Mil
	RETtoEBP
	PUSH EAX
	MOV  EAX, 1000
	MOV  EBX, EAX
	IMUL EAX, EBX
	POP  EBX
	IMUL EAX, EBX
	RETfromEBP

F23: ; cr
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	CALL F2 ; emit
	RETfromEBP

F24: ; space
	RETtoEBP
	PUSH EAX
	MOV  EAX, 32
	CALL F2 ; emit
	RETfromEBP

F25: ; negate
	RETtoEBP
	PUSH EAX
	MOV  EAX, 0
	XCHG EAX, [ESP]
	MOV  EBX, EAX
	POP  EAX
	SUB  EAX, EBX
	RETfromEBP

F28: ; (.)
	RETtoEBP
	CALL F16 ; +L
	PUSH EAX
	LEA  EAX, [I27] ; #n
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
	JZ   Tgt29
	PUSH EAX
	MOV  EAX, 1
	MOV  EBX, EAX
	LEA  EAX, [I27] ; #n
	MOV  [EAX], BL
	POP  EAX
	CALL F25 ; negate
Tgt29:
Tgt30:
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
	JZ   Tgt31
	ADD  EAX, 7
Tgt31:
	CALL F15 ; c!a-
	TEST EAX, EAX
	JNZ  Tgt30
	POP  EAX
	PUSH EAX
	LEA  EAX, [I27] ; #n
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt32
	PUSH EAX
	MOV  EAX, 45
	CALL F15 ; c!a-
Tgt32:
	PUSH EAX
	MOV  EAX, ECX
	INC  EAX
	CALL F19 ; ztype
	CALL F17 ; -L
	RETfromEBP

F33: ; .
	RETtoEBP
	CALL F28 ; (.)
	CALL F24 ; space
	RETfromEBP

F34: ; strlen
	RETtoEBP
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, ECX
	MOV  EBX, EAX
	LEA  EAX, [EDI+0]
	MOV  [EAX], EBX
	POP  EAX
	MOV  ECX, EAX
	MOV  EAX, 0
Tgt35:
	INC  EAX
	PUSH EAX
	MOV  EAX, ECX
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	INC  ECX
	TEST EAX, EAX
	POP  EAX
	JNZ  Tgt35
	DEC  EAX
	PUSH EAX
	LEA  EAX, [EDI+0]
	MOV  EAX, [EAX]
	MOV  ECX, EAX
	POP  EAX
	SUB  EDI, 24
	RETfromEBP

F37: ; x++
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I36]
	INC  EAX
	MOV  [I36], EAX
	POP  EAX
	RETfromEBP

F38: ; x--
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I36]
	DEC  EAX
	MOV  [I36], EAX
	POP  EAX
	RETfromEBP

F39: ; x+4
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I36]
	ADD  EAX, 4
	MOV  [I36], EAX
	POP  EAX
	RETfromEBP

F40: ; x-4
	RETtoEBP
	PUSH EAX
	MOV  EAX, [I36]
	SUB  EAX, 4
	MOV  [I36], EAX
	POP  EAX
	RETfromEBP

F41: ; t0
	RETtoEBP
	CALL F23 ; cr
	PUSH EAX
	MOV  EAX, 116
	CALL F2 ; emit
	CALL F33 ; .
	RETfromEBP

F42: ; t1
	RETtoEBP
	PUSH EAX
	MOV  EAX, 1
	CALL F41 ; t0
	PUSH EAX
	LEA  EAX, [S43]
	CALL F19 ; ztype
	RETfromEBP

F44: ; t2
	RETtoEBP
	PUSH EAX
	MOV  EAX, 2
	CALL F41 ; t0
	PUSH EAX
	MOV  EAX, 1234
	PUSH EAX
	LEA  EAX, [S45]
	CALL F34 ; strlen
	CALL F33 ; .
	CALL F33 ; .
	RETfromEBP

F46: ; t4
	RETtoEBP
	PUSH EAX
	MOV  EAX, 4
	CALL F41 ; t0
	CALL F18 ; 0=
	TEST EAX, EAX
	POP  EAX
	JZ   Tgt47
	PUSH EAX
	MOV  EAX, 110
	CALL F2 ; emit
	RETfromEBP
Tgt47:
	PUSH EAX
	MOV  EAX, 121
	CALL F2 ; emit
	RETfromEBP

F48: ; t5
	RETtoEBP
	PUSH EAX
	MOV  EAX, 5
	CALL F41 ; t0
	PUSH EAX
	LEA  EAX, [I26] ; buf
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
	LEA  EAX, [I26] ; buf
	CALL F19 ; ztype
	CALL F24 ; space
	RETfromEBP

F49: ; t6
	RETtoEBP
	PUSH EAX
	MOV  EAX, 6
	CALL F41 ; t0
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
	CALL F33 ; .
	PUSH EAX
	LEA  EAX, [S50]
	CALL F19 ; ztype
	RETfromEBP

F51: ; t7
	RETtoEBP
	PUSH EAX
	MOV  EAX, 7
	CALL F41 ; t0
	PUSH EAX
	LEA  EAX, [S52]
	CALL F19 ; ztype
	RETfromEBP

F53: ; t8
	RETtoEBP
	PUSH EAX
	MOV  EAX, 8
	CALL F41 ; t0
	PUSH EAX
	MOV  EAX, 3344
	CALL F33 ; .
	PUSH EAX
	MOV  EAX, -3344
	CALL F33 ; .
	PUSH EAX
	MOV  EAX, 4660
	CALL F33 ; .
	PUSH EAX
	MOV  EAX, 1234
	PUSH EAX
	MOV  EAX, 16
	MOV  [I3], EAX
	POP  EAX
	CALL F33 ; .
	PUSH EAX
	MOV  EAX, 10
	MOV  [I3], EAX
	POP  EAX
	RETfromEBP

F54: ; t9
	RETtoEBP
	PUSH EAX
	MOV  EAX, 9
	CALL F41 ; t0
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
	CALL F33 ; .
	CALL F33 ; .
	CALL F33 ; .
	RETfromEBP

F55: ; t10
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	CALL F41 ; t0
	PUSH EAX
	MOV  EAX, 103
	MOV  EBX, EAX
	LEA  EAX, [I36] ; x
	MOV  [EAX], BL
	POP  EAX
	PUSH EAX
	LEA  EAX, [I36] ; x
	MOV  AL, [EAX]
	AND  EAX, 0xFF
	PUSH EAX
	CALL F33 ; .
	CALL F2 ; emit
	RETfromEBP

F56: ; t11
	RETtoEBP
	PUSH EAX
	MOV  EAX, 11
	CALL F41 ; t0
	PUSH EAX
	MOV  EAX, 115
	CALL F2 ; emit
	PUSH EAX
	MOV  EAX, 999
	CALL F22 ; Mil
	PUSH EAX
	CALL F28 ; (.)
Tgt57:
	DEC  EAX
	JNZ  Tgt57
	PUSH EAX
	MOV  EAX, 101
	CALL F2 ; emit
	RETfromEBP

F58: ; t12
	RETtoEBP
	PUSH EAX
	MOV  EAX, 12
	CALL F41 ; t0
	ADD  EDI, 24
	PUSH EAX
	LEA  EAX, [S59]
	MOV  EBX, EAX
	LEA  EAX, [EDI+12]
	MOV  [EAX], EBX
	POP  EAX
	ADD  EDI, 24
	PUSH EAX
	MOV  EAX, 17
	MOV  EBX, EAX
	LEA  EAX, [EDI+12]
	MOV  [EAX], EBX
	POP  EAX
	PUSH EAX
	LEA  EAX, [EDI+12]
	MOV  EAX, [EAX]
	CALL F33 ; .
	SUB  EDI, 24
	PUSH EAX
	LEA  EAX, [EDI+12]
	MOV  EAX, [EAX]
	CALL F19 ; ztype
	SUB  EDI, 24
	RETfromEBP

F60: ; t999
	RETtoEBP
	PUSH EAX
	LEA  EAX, [S61]
	CALL F19 ; ztype
	CALL F23 ; cr
	CALL F1 ; bye
	RETfromEBP

F62: ; main
	RETtoEBP
	PUSH EAX
	MOV  EAX, 10
	MOV  [I3], EAX
	POP  EAX
	CALL F42 ; t1
	CALL F44 ; t2
	PUSH EAX
	MOV  EAX, 0
	CALL F46 ; t4
	PUSH EAX
	MOV  EAX, 1
	CALL F46 ; t4
	CALL F48 ; t5
	CALL F49 ; t6
	CALL F51 ; t7
	CALL F53 ; t8
	CALL F54 ; t9
	CALL F55 ; t10
	CALL F56 ; t11
	CALL F58 ; t12
	CALL F23 ; cr
	CALL F60 ; t999
	CALL F23 ; cr
	PUSH EAX
	LEA  EAX, [S63]
	CALL F19 ; ztype
	RETfromEBP

;================= data ====================
section '.data' data readable writeable
;---------------------------------------------

; code: 10000 entries, 485 used
; heap: 5000 bytes, 76 used
; symbols: 1000 entries, 64 used
S43      db "hello world!", 0
S45      db "hello", 0
S50      db "(should print 666)", 0
S52      db "test ztype ...", 0
S59      db "-L3-", 0
S61      db "bye", 0
S63      db "still here? s", 0
I3       rd   1 ; base
I26      rd   3 ; buf
I27      rd   1 ; #n
I36      rd   1 ; x
I64      rd   1 ; pv
A        rd   1
rstk     rd 256
locs     rd 500

;=============================================
section '.idata' import data readable
;---------------------------------------------
library msvcrt, 'msvcrt.dll', kernel32, 'kernel32.dll'
import msvcrt, printf,'printf', getch,'_getch'
import kernel32, ExitProcess,'ExitProcess'
