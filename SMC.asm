
            .ORIG x3000
            br start

; data section for constants

RESULT      .BLKW #1
CURRNUM     .BLKW #1
DIGCOUNT    .BLKW #1            
STACK       .fill x4000 ;   stack grows from x4000 downwards
MULT        .fill x2a   ;   "*" multiply
PLUS        .fill x2b   ;   "+" add
MINUS       .fill x2d   ;   "-" minus
DIV         .fill x2f   ;   "/" divide
ZERO        .fill x30    ;   ASCII to decimal conversion and number 0
NINE        .fill x39   ;   number 9
PER         .fill x2e   ;   "." period
TITLE       .STRINGZ "SMC RPN calculator\nEnter numbers up to 4 digits or +, -, *, /, or .\n"
COMMA       .fill x2c
OP_PRPT     .FILL x3F
TOS         .STRINGZ "\nResult: check RESULT in mem"
MIN2        .fill xC001 ;   -x3FFF to check for at least two items
SPACE       .FILL x20
NEWLINE     .FILL x0A
SAVED_OP    .blkw #1
USR_PRPT    .FILL x3E


            ; Print title and instructions
START       LD R4, STACK    ;   Initialize

            AND R0, R0, #0
            ST R0, CURRNUM  ;   clear currnum
            ST R0, DIGCOUNT ;   clear digcount
            LEA R0, TITLE
            PUTS
            LD R0, USR_PRPT ;   prompt
            OUT
            
            ; Read character from keyboard
GET_CHAR    GETC
            OUT     ;   echo char
            
            ;   check for space delimiter
            LD R1, SPACE
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1  ; R2 = char - space
            BRz DO_DELIM
            
            ; check for newline
            LD R1, NEWLINE
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1  ; R2 = char - newline
            BRz DO_DELIM_NL
            
            ; check for valid characters
            ; 2a <= char <= 39 are possibly valid
            ; char x2c "," is invalid, rest are valid
            
            ; (Lower bound)
            LD R1, MULT
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1  ;   R2 = R0 - x2a
            BRn GET_CHAR    ;   too small, ignore it
            
            ;  (Upper bound)
            LD R1, NINE
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1  ;   R2 = R0 - x39
            BRp GET_CHAR    ;   too large, ignore it
            
            ;  (check for comma)
            LD R1, COMMA
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1  ;   R2 = R0 - x39
            BRz GET_CHAR    ;   it's a comma, invalid and ignore
            
            ;  (check for period)
            LD R1, PER
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1  ;   R2 = R0 - x2e
            BRz FINISH_INPUT
            
            ; num or op
            LD R1, ZERO
            NOT R1, R1
            ADD R1, R1, #1
            ADD R2, R0, R1 ; R2 = char - 0
            BRzp ISNUM     ; If 0 or pos, it's 0 through 9
            BR IS_OP
            
ISNUM      ;   load current number
            LD R0, CURRNUM
            
            ;   currnum * 10
            ADD R3, R0, R0  ;   R3 = 2N
            ADD R3, R3, R3  ;   R3 = 4N
            ADD R3, R3, R0  ;   R3 = 5N
            ADD R3, R3, R3  ;   R3 = 10N
            
            ;   add a new digit
            ADD R3, R3, R2  ;   R3 = 10N + digit
            
            ;   save new current number
            ST R3, CURRNUM
            
            ;   increment digit count
            LD R1, DIGCOUNT
            ADD R1, R1, #1
            ST R1, DIGCOUNT
            
            ;   if DIGCOUNT == 4, automatically push the number
            ADD R1, R1, #-4
            BRz AUTO_PUSH_4DIG
            
            BR GET_CHAR
            
AUTO_PUSH_4DIG
            JSR PUSH_CURR
            JSR DO_DELIM_4 ;   indicate the next number is being typed
            BR GET_CHAR
            
PUSH_CURR   LD R1, DIGCOUNT
            BRz PUSH_CURR_DONE  ;   no number being typed
            
            LD R0, CURRNUM      ;   load completed number
            ADD R4, R4, #-1     ;   push it
            STR R0, R4, #0
            
            AND R0, R0, #0
            ST R0, CURRNUM      ;   clear current number
            ST R0, DIGCOUNT     ;   clear digit count
            
PUSH_CURR_DONE
            RET
            
        
IS_OP       ; make sure stack has at least 2 numbers (R4 <= x3FFE)
            ST R0, SAVED_OP
            JSR PUSH_CURR
            LD R0, SAVED_OP
            
            LD R1, MIN2 
            ADD R1, R4, R1  ; R4 - x3FFF
            BRzp OP_ERR     ; If R4 is x3FFF or x4000, not enough items

            ; check which operator was pressed
            LD R1, PLUS
            NOT R1, R1
            ADD R1, R1, #1
            ADD R1, R0, R1
            BRz OP_ADD      ;   if result was 0, its plus, branch to add operation

            LD R1, MINUS
            NOT R1, R1
            ADD R1, R1, #1
            ADD R1, R0, R1
            BRz OP_SUB      ;   if result was 0, its minus, branch to subtract operation

            LD R1, MULT
            NOT R1, R1
            ADD R1, R1, #1
            ADD R1, R0, R1
            BRz OP_MULT     ;   if result was 0, its multiplication, branch to multiplication operation

            LD R1, DIV
            NOT R1, R1
            ADD R1, R1, #1
            ADD R1, R0, R1
            BRz OP_DIV      ;   if result was 0, it's division, branch to division operation
            BR GET_CHAR     ;   it wasnt any of it so just try to read another character from user


OP_ADD      LDR R1, R4, #0  ; R1 = B
            ADD R4, R4, #1
            LDR R2, R4, #0  ; R2 = A
            ADD R4, R4, #1

            ; Check signs of A and B
            ADD R1, R1, #0
            BRn ADD_B_NEG

ADD_B_POS   ADD R2, R2, #0
            BRn ADD_SAFE       ; B positive, A negative = safe

            ; both positive
            ADD R0, R1, R2
            BRn NUM_ERR        ; positive + positive became negative
            BR PUSH_RES

ADD_B_NEG   ADD R2, R2, #0
            BRzp ADD_SAFE      ; B negative, A positive/zero = safe

            ; both negative
            ADD R0, R1, R2
            BRzp NUM_ERR       ; negative + negative became positive/zero
            BR PUSH_RES

ADD_SAFE    ADD R0, R1, R2
            BR PUSH_RES

OP_SUB      LDR R1, R4, #0  ; R1 = B
            ADD R4, R4, #1
            LDR R2, R4, #0  ; R2 = A
            ADD R4, R4, #1

            ; if A positive and B negative, result should be positive
            ADD R2, R2, #0
            BRn SUB_A_NEG

SUB_A_POS   ADD R1, R1, #0
            BRzp SUB_SAFE      ; A positive, B positive = safe

            ; A positive, B negative
            NOT R3, R1
            ADD R3, R3, #1    ; R3 = -B
            ADD R0, R2, R3    ; A - B
            BRn NUM_ERR       ; should not become negative
            BR PUSH_RES

SUB_A_NEG   ADD R1, R1, #0
            BRn SUB_SAFE      ; A negative, B negative = safe

            ; A negative, B positive
            NOT R3, R1
            ADD R3, R3, #1    ; R3 = -B
            ADD R0, R2, R3    ; A - B
            BRzp NUM_ERR      ; should not become positive/zero
            BR PUSH_RES

SUB_SAFE    NOT R3, R1
            ADD R3, R3, #1
            ADD R0, R2, R3
            BR PUSH_RES
            
STRT_PTR    BR START          ; go to start to help with range

OP_MULT     LDR R1, R4, #0  ; pop B
            ADD R4, R4, #1
            LDR R2, R4, #0  ; pop A
            ADD R4, R4, #1
            
            AND R0, R0, #0
            
            ADD R1, R1, #0
            BRz PUSH_RES    ;   if B is 0 then result is 0
            
MULT_LOOP   ADD R3, R0, R2
            BRn NUM_ERR     ; positive result wrapped negative = overflow

            ADD R0, R3, #0  ; accept new result
            ADD R1, R1, #-1
            BRp MULT_LOOP
            
            BR PUSH_RES

OP_DIV      LDR R1, R4, #0  ; pop B (divisor)
            ADD R4, R4, #1
            
            ADD R1, R1, #0  ; check divisor
            BRz OP_ERR      ; divide by zero error
            
            LDR R2, R4, #0  ; pop A (dividend)
            ADD R4, R4, #1
            
            AND R0, R0, #0
            NOT R1, R1
            ADD R1, R1, #1  ; negate B
DIV_LOOP    ADD R2, R2, R1  ; A = A - B
            BRn DIV_DONE
            ADD R0, R0, #1  ; quotient++
            BR DIV_LOOP
            
DIV_DONE    BR PUSH_RES

            
DO_DELIM    JSR PUSH_CURR
            BR GET_CHAR
            

            
DO_DELIM_NL JSR PUSH_CURR
            LD R0, USR_PRPT
            OUT
            BR GET_CHAR
    
DO_DELIM_4  LD R0, NEWLINE
            OUT
            LD R0, USR_PRPT
            OUT
            RET
            
PUSH_RES    ADD R4, R4, #-1 ; push R0 back to stack
            STR R0, R4, #0
            BR GET_CHAR
            
FINISH_INPUT
            JSR PUSH_CURR
            BR DO_FINISH
            
STACKPTR    .FILL x4000
RESULTPTR   .FILL RESULT

DO_FINISH   LD R1, STACKPTR

            NOT R1, R1
            ADD R1, R1, #1
            
            ADD R2, R4, R1  ; is stack empty?
            BRz EMPTY_ERR
            
            LDR R0, R4, #0  ; final answer
            LD R1, RESULTPTR
            STR R0, R1, #0  ; store final answer into result
            LEA R0, TOS
            PUTS
            LDI R0, RESULTPTR
            OUT
            HALT


ERROR       .STRINGZ "\n$Stack empty!\n\n"

ERROR_OP    .STRINGZ "\n?Invalid operation.\n\n"

ERR_NUM     .STRINGZ "\n!Overflow!\n\n"

EMPTY_ERR   LEA R0, ERROR
            PUTS
            BR START
            
NUM_ERR     LEA R0, ERR_NUM
            PUTS
            BR STRT_PTR     ;   use start pointer due to range shortage

OP_ERR      LEA R0, ERROR_OP
            PUTS
            BR STRT_PTR     ;   use start pointer due to range shortage

            .END
