INCLUDE Irvine32.inc

AddStudent      PROTO
DisplayStudents PROTO
SearchStudent   PROTO
SortStudents    PROTO
CalculateResults PROTO

;  CONSTANTS
MAX_STUDENTS = 5
SUBJECTS     = 3
NAME_LEN     = 20          ; chars per name slot (including null)
MAX_MARK     = 100         ; each subject is out of 100
TOTAL_MAX    = MAX_MARK * SUBJECTS   ; 300

.data

menu        BYTE 0dh,0ah,
            "========== STUDENT RESULT SYSTEM =========",0dh,0ah,
            "1. Add Student Record",0dh,0ah,
            "2. Display All Records",0dh,0ah,
            "3. Search Student by Roll No.",0dh,0ah,
            "4. Sort Students by Total Marks",0dh,0ah,
            "5. Calculate Results",0dh,0ah,
            "6. Exit",0dh,0ah,
            "Enter Choice: ",0

msgName     BYTE "Enter Student Name: ",0
msgRoll     BYTE "Enter Roll Number : ",0
msgSubj     BYTE "Enter Marks for Subject ",0   ; followed by subject num
msgSearch   BYTE "Enter Roll Number to Search: ",0
msgFound    BYTE "Record Found:",0dh,0ah,0
msgNotFound BYTE "Record Not Found.",0dh,0ah,0
msgFull     BYTE "Student list is full.",0dh,0ah,0
msgSorted   BYTE "Records sorted by total marks (high to low).",0dh,0ah,0
msgDone     BYTE "Results calculated.",0dh,0ah,0
msgHeader   BYTE "Name  Roll S1 S2 S3 Total Pct Result",0dh,0ah,
            "-------------------------------------------",0dh,0ah,0
msgColon    BYTE ": ",0
msgPass     BYTE "PASS",0
msgFail     BYTE "FAIL",0
msgPct      BYTE "%",0
msgName2    BYTE "Name   : ",0
msgRoll2    BYTE "Roll   : ",0
msgTotal2   BYTE "Total  : ",0
msgPct2     BYTE "Pct    : ",0
msgResult2  BYTE "Result : ",0
msgMarks2   BYTE "Marks  : ",0
msgInvalidMark BYTE "Invalid! Enter marks between 0 and 100: ",0
msgNotCalc     BYTE "---",0
msgNoResult    BYTE "N/A",0
space       BYTE " ",0
newline     BYTE 0dh,0ah,0

; Student data arrays 
studentCount    DWORD 0
choice          DWORD ?
searchRoll      DWORD ?


names       BYTE MAX_STUDENTS * NAME_LEN DUP(0)

; Roll numbers
rolls       DWORD MAX_STUDENTS DUP(0)


marks       DWORD MAX_STUDENTS * SUBJECTS DUP(0)

totals      DWORD MAX_STUDENTS DUP(0)
percentages DWORD MAX_STUDENTS DUP(0)

.code

;  MAIN
main PROC

MENU_LOOP:
    mov  edx, OFFSET menu
    call WriteString

    call ReadInt
    mov  choice, eax

    cmp  eax, 1
    je   DO_ADD
    cmp  eax, 2
    je   DO_DISPLAY
    cmp  eax, 3
    je   DO_SEARCH
    cmp  eax, 4
    je   DO_SORT
    cmp  eax, 5
    je   DO_CALC
    cmp  eax, 6
    je   DO_EXIT

    jmp  MENU_LOOP

DO_ADD:
    INVOKE AddStudent           

    jmp  MENU_LOOP

DO_DISPLAY:
    INVOKE DisplayStudents    
    jmp  MENU_LOOP

DO_SEARCH:
    INVOKE SearchStudent
    jmp  MENU_LOOP

DO_SORT:
    INVOKE SortStudents
    jmp  MENU_LOOP

DO_CALC:
    INVOKE CalculateResults
    jmp  MENU_LOOP

DO_EXIT:
    exit

main ENDP

PrintNum PROC
    call WriteDec
    mov  al, ' '
    call WriteChar
    ret
PrintNum ENDP

PrintRecord PROC
    ; Name 
    mov  eax, esi
    mov  ebx, NAME_LEN
    mul  ebx                        ; eax = esi * NAME_LEN
    lea  edx, names
    add  edx, eax
    call WriteString                ; Irvine WriteString uses EDX

    mov  al, ' '
    call WriteChar

    ; Roll 
    mov  eax, rolls[esi*4]
    call WriteDec
    mov  al, ' '
    call WriteChar

    ; Marks  S0..S2 
    mov  edi, 0                     ; subject counter
PR_MARK_LOOP:
    cmp  edi, SUBJECTS
    jge  PR_AFTER_MARKS

    ; offset into marks[] = (esi * SUBJECTS + edi) * 4
    mov  eax, esi
    mov  ebx, SUBJECTS
    imul eax, ebx                   ; eax = esi * SUBJECTS  

    add  eax, edi                   ; + subject index
    mov  eax, marks[eax*4]
    call WriteDec
    mov  al, ' '
    call WriteChar

    inc  edi
    jmp  PR_MARK_LOOP

PR_AFTER_MARKS:
   ; Total 
    mov  eax, totals[esi*4]
    cmp  eax, 0
    jne  PR_SHOW_TOTAL
    ; check if all marks are also 0 (not calculated)
    ; use percentages as the flag — 0 means not yet calculated
    mov  ebx, percentages[esi*4]
    cmp  ebx, 0
    jne  PR_SHOW_TOTAL
    mov  edx, OFFSET msgNotCalc
    call WriteString
    mov  al, ' '
    call WriteChar
    jmp  PR_SKIP_PCT
PR_SHOW_TOTAL:
    call WriteDec
    mov  al, ' '
    call WriteChar

    ;  Percentage 
    mov  eax, percentages[esi*4]
    call WriteDec
    mov  edx, OFFSET msgPct
    call WriteString
    mov  al, ' '
    call WriteChar

    ;  PASS / FAIL  (pass >= 40%) 
    mov  eax, percentages[esi*4]
    cmp  eax, 40
    jl   PR_FAIL
    mov  edx, OFFSET msgPass
    call WriteString
    jmp  PR_CRLF
PR_FAIL:
    mov  edx, OFFSET msgFail
    call WriteString
    jmp  PR_CRLF

PR_SKIP_PCT:
    mov  edx, OFFSET msgNotCalc
    call WriteString
    mov  al, ' '
    call WriteChar
    mov  edx, OFFSET msgNoResult
    call WriteString

PR_CRLF:
    call Crlf
    ret
PrintRecord ENDP

;  AddStudent
AddStudent PROC

    ; Check capacity 
    mov  eax, studentCount
    cmp  eax, MAX_STUDENTS
    jl   AS_OK
    mov  edx, OFFSET msgFull
    call WriteString
    ret
AS_OK:
    mov  ebx, studentCount          ; EBX = current student index
                                    ; (held in EBX throughout so
                                    ;  ReadString can use ECX freely)

    ; Name input 
    mov  edx, OFFSET msgName
    call WriteString

    ; Compute pointer into names[ebx * NAME_LEN]
    mov  eax, ebx
    mov  ecx, NAME_LEN
    imul eax, ecx                   ; eax = ebx * NAME_LEN 
    lea  edx, names
    add  edx, eax                   ; EDX -> name slot for this student

   
    mov  ecx, NAME_LEN - 1          ; max chars to read
    call ReadString                 ; reads into [EDX], returns len in EAX
                                    ; ECX is clobbered here — that is OK
                                    ; because we saved index in EBX 

    ; Roll number 
    mov  edx, OFFSET msgRoll
    call WriteString
    call ReadInt                    ; result in EAX
    mov  rolls[ebx*4], eax

    ;  Marks for each subject 
    mov  esi, 0                     ; subject counter

AS_MARKS_LOOP:
    cmp  esi, SUBJECTS
    jge  AS_DONE_MARKS

    ; Print "Enter Marks for Subject X: "
    mov  edx, OFFSET msgSubj
    call WriteString
    mov  eax, esi
    inc  eax                        ; display as 1-based
    call WriteDec
    mov  edx, OFFSET msgColon
    call WriteString

    call ReadInt                    ; mark value now in EAX
AS_VALIDATE:
    cmp  eax, 0
    jl   AS_INVALID
    cmp  eax, 100
    jle  AS_VALID
AS_INVALID:
    mov  edx, OFFSET msgInvalidMark
    call WriteString
    call ReadInt
    jmp  AS_VALIDATE
AS_VALID:
    mov  edi, eax                   ; save valid mark in EDI

    ; Compute offset = (ebx * SUBJECTS + esi)
    mov  eax, ebx
    mov  ecx, SUBJECTS
    imul eax, ecx                   ; eax = ebx * SUBJECTS  
    add  eax, esi                   ; + subject index
    mov  marks[eax*4], edi          ; store mark, not index

    inc  esi
    jmp  AS_MARKS_LOOP

AS_DONE_MARKS:
    inc  studentCount
    call Crlf
    ret

AddStudent ENDP

;  DisplayStudents
DisplayStudents PROC

    mov  eax, studentCount
    cmp  eax, 0
    jne  DS_OK
    mov  edx, OFFSET msgNotFound
    call WriteString
    ret

DS_OK:
    mov  edx, OFFSET msgHeader
    call WriteString

    mov  esi, 0                     ; student index

DS_LOOP:
    cmp  esi, studentCount
    jge  DS_DONE

    call PrintRecord                ; full record output

    inc  esi
    jmp  DS_LOOP

DS_DONE:
    call Crlf
    ret

DisplayStudents ENDP

;  SearchStudent

SearchStudent PROC

    mov  edx, OFFSET msgSearch
    call WriteString
    call ReadInt
    mov  searchRoll, eax

    mov  esi, 0

SS_LOOP:
    cmp  esi, studentCount
    jge  SS_NOT_FOUND

    mov  eax, rolls[esi*4]
    cmp  eax, searchRoll
    je   SS_FOUND

    inc  esi
    jmp  SS_LOOP

SS_FOUND:
  
    mov  edx, OFFSET msgFound
    call WriteString

    ; Name
    mov  edx, OFFSET msgName2
    call WriteString
    mov  eax, esi
    mov  ebx, NAME_LEN
    imul eax, ebx
    lea  edx, names
    add  edx, eax
    call WriteString
    call Crlf

    ; Roll
    mov  edx, OFFSET msgRoll2
    call WriteString
    mov  eax, rolls[esi*4]
    call WriteDec
    call Crlf

    ; Marks
    mov  edx, OFFSET msgMarks2
    call WriteString
    mov  edi, 0
SS_MARK_LOOP:
    cmp  edi, SUBJECTS
    jge  SS_AFTER_MARKS
    mov  eax, esi
    mov  ebx, SUBJECTS
    imul eax, ebx
    add  eax, edi
    mov  eax, marks[eax*4]
    call WriteDec
    mov  al, ' '
    call WriteChar
    inc  edi
    jmp  SS_MARK_LOOP
SS_AFTER_MARKS:
    call Crlf

   ; Total
    mov  edx, OFFSET msgTotal2
    call WriteString
    mov  eax, totals[esi*4]
    mov  ebx, percentages[esi*4]
    cmp  eax, 0
    jne  SS_SHOW_TOTAL
    cmp  ebx, 0
    jne  SS_SHOW_TOTAL
    mov  edx, OFFSET msgNotCalc
    call WriteString
    call Crlf

    ; Percentage — not calculated
    mov  edx, OFFSET msgPct2
    call WriteString
    mov  edx, OFFSET msgNotCalc
    call WriteString
    call Crlf

    ; Result — not calculated
    mov  edx, OFFSET msgResult2
    call WriteString
    mov  edx, OFFSET msgNoResult
    call WriteString
    call Crlf
    call Crlf
    ret

SS_SHOW_TOTAL:
    call WriteDec
    call Crlf

    ; Percentage
    mov  edx, OFFSET msgPct2
    call WriteString
    mov  eax, percentages[esi*4]
    call WriteDec
    mov  edx, OFFSET msgPct
    call WriteString
    call Crlf

    ; Pass / Fail
    mov  edx, OFFSET msgResult2
    call WriteString
    mov  eax, percentages[esi*4]
    cmp  eax, 40
    jl   SS_FAIL
    mov  edx, OFFSET msgPass
    call WriteString
    jmp  SS_DONE
SS_FAIL:
    mov  edx, OFFSET msgFail
    call WriteString
SS_DONE:
    call Crlf
    call Crlf
    ret

SS_NOT_FOUND:
    mov  edx, OFFSET msgNotFound
    call WriteString
    ret

SearchStudent ENDP

;  CalculateResults

CalculateResults PROC

    mov  esi, 0                     ; student index

CR_OUTER:
    cmp  esi, studentCount
    jge  CR_DONE

    ; Sum subject marks 
    xor  eax, eax                   ; running total = 0
    mov  edi, 0                     ; subject counter

CR_INNER:
    cmp  edi, SUBJECTS
    jge  CR_STORE

    ; offset = (esi * SUBJECTS + edi) * 4
    push eax                        ; save running total
    mov  eax, esi
    mov  ebx, SUBJECTS
    imul eax, ebx                   ;  imul keeps result in EAX only
    add  eax, edi
    mov  ecx, marks[eax*4]          ; ECX = this subject's mark
    pop  eax                        ; restore running total
    add  eax, ecx                   ; accumulate

    inc  edi
    jmp  CR_INNER

CR_STORE:
    mov  totals[esi*4], eax         ; save total

    ; Percentage = total * 100 / 300 
    ; SHR /2 was wrong. Use proper integer division.
    mov  edx, 0                     ; zero-extend EAX into EDX:EAX
    imul eax, 100                   ; eax = total * 100
    mov  ecx, TOTAL_MAX             ; ecx = 300
    div  ecx                        ; eax = (total*100) / 300
    mov  percentages[esi*4], eax

    inc  esi
    jmp  CR_OUTER

CR_DONE:
    mov  edx, OFFSET msgDone
    call WriteString
    call Crlf
    ret

CalculateResults ENDP

;  SortStudents  – Bubble Sort, descending by total

SortStudents PROC

    mov  ecx, studentCount
    cmp  ecx, 2
    jl   SS2_DONE

    dec  ecx

SS2_OUTER:
    push ecx
    mov  esi, 0

SS2_INNER:
    pop  ecx
    push ecx
    mov  ebx, studentCount
    sub  ebx, ecx
    cmp  esi, ebx
    jl   SS2_DO_COMPARE         ; ? defined below, inside same PROC
    jmp  SS2_NEXT_PASS

SS2_DO_COMPARE:
    mov  edi, esi
    inc  edi

    mov  eax, totals[esi*4]
    mov  ebx, totals[edi*4]
    cmp  eax, ebx
    jl   SS2_DO_SWAP            ; ? also defined below
    jmp  SS2_NO_SWAP

SS2_DO_SWAP:
    ; swap totals
    mov  totals[esi*4], ebx
    mov  totals[edi*4], eax

    ; swap percentages
    mov  eax, percentages[esi*4]
    mov  ebx, percentages[edi*4]
    mov  percentages[esi*4], ebx
    mov  percentages[edi*4], eax

    ; swap rolls
    mov  eax, rolls[esi*4]
    mov  ebx, rolls[edi*4]
    mov  rolls[esi*4], ebx
    mov  rolls[edi*4], eax

    ; swap name rows
    push esi
    push edi
    push ecx

    mov  eax, esi
    mov  ecx, NAME_LEN
    imul eax, ecx
    lea  esi, names
    add  esi, eax

    mov  eax, [esp+4]
    mov  ecx, NAME_LEN
    imul eax, ecx
    lea  edi, names
    add  edi, eax

    mov  ecx, NAME_LEN
SS2_NAME_SWAP:
    mov  al,  [esi]
    mov  ah,  [edi]
    mov  [edi], al
    mov  [esi], ah
    inc  esi
    inc  edi
    loop SS2_NAME_SWAP

    pop  ecx
    pop  edi
    pop  esi

    ; swap marks rows
    push ecx
    mov  ecx, SUBJECTS
    push esi
    push edi

    mov  eax, esi
    mov  ebx, SUBJECTS
    imul eax, ebx
    shl  eax, 2
    lea  esi, marks
    add  esi, eax

    pop  edi
    push edi
    mov  eax, edi
    mov  ebx, SUBJECTS
    imul eax, ebx
    shl  eax, 2
    lea  edi, marks
    add  edi, eax

SS2_MARKS_SWAP:
    mov  eax, [esi]
    mov  ebx, [edi]
    mov  [esi], ebx
    mov  [edi], eax
    add  esi, 4
    add  edi, 4
    loop SS2_MARKS_SWAP

    pop  edi
    pop  esi
    pop  ecx

SS2_NO_SWAP:
    inc  esi
    jmp  SS2_INNER

SS2_NEXT_PASS:
    pop  ecx
    dec  ecx
    jz   SS2_DONE
    jmp  SS2_OUTER

SS2_DONE:
    mov  edx, OFFSET msgSorted
    call WriteString
    call Crlf
    ret

SortStudents ENDP

END main