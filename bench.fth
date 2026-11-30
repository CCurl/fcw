code
; -----------------------------------------------------
; Some Simple benchmarks
; -----------------------------------------------------
end-code

// -----------------------------------------------------
: @a  a@ @ ;				: !a  a@ ! ;
: @a+ @a  a@ 4 + a! ;		: !a+ !a  a@ 4 + a! ;
: @a- @a  a@ 4 - a! ;		: !a- !a  a@ 4 - a! ;

: c@a   a@ c@ ;				: c!a   a@ c! ;
: c@a+  c@a  a+ ;			: c!a+  c!a  a+ ;
: c@a-  c@a  a- ;			: c!a-  c!a  a- ;

// -----------------------------------------------------
: +L +locs  a@ l0 ! ;
: -L l0 @ a!  -locs ;

: 0= 0 = ;
: ztype ( a-- ) +L  a!
	begin
		c@a+ dup 0= 
		if drop -L exit then
		emit
	again ;

// -----------------------------------------------------
: cr 10 emit ;
: space 32 emit ;
: negate 0 swap - ;

var base 
var buf 3 allot
var #n
: (.) ( n-- )
	+L #n a! 0 dup c!a- c!a-
	dup 0 < if 1 #n c! negate then
	begin
		base @ /mod swap '0' + 
		dup '9' > if 7 + then
		c!a- dup
	while drop
	#n c@ if '-' c!a- then
	a@ 1+ ztype -L ;
: . (.) space ;

// -----------------------------------------------------
: Mil ( n--m ) 1000 dup * * ;

: main
	10 base !
	's' emit 999 Mil dup (.) begin 1- dup while 'e' emit
	cr s" bye" ztype cr 
	bye ;
