; ==========================================================
; LAMPU LALU LINTAS 3 LED + HITUNG MUNDUR 2 DIGIT (AT89C51)
; Kristal 12 MHz
; P1.0 = LED MERAH   (10 detik)
; P1.1 = LED KUNING  (3 detik)
; P1.2 = LED HIJAU   (10 detik)
; P0   = segmen A-G,DP (common cathode, aktif HIGH)
; P3.4 = digit puluhan (aktif LOW)
; P3.5 = digit satuan  (aktif LOW)
; Urutan: MERAH -> HIJAU -> KUNING -> MERAH ...
; ==========================================================

ORG 0000H
    LJMP START

COUNT EQU 30H           ; nilai hitung mundur
TENS  EQU 31H           ; digit puluhan
UNITS EQU 32H           ; digit satuan

START:
    MOV SP,#60H
    MOV TMOD,#01H       ; Timer0 mode 1 (16 bit)
    MOV P0,#00H
    MOV P1,#00H
    SETB P3.4           ; kedua digit mati
    SETB P3.5

MAIN:
    MOV P1,#01H         ; MERAH nyala
    MOV COUNT,#10
    ACALL HITUNG_MUNDUR

    MOV P1,#04H         ; HIJAU nyala
    MOV COUNT,#10
    ACALL HITUNG_MUNDUR

    MOV P1,#02H         ; KUNING nyala
    MOV COUNT,#3
    ACALL HITUNG_MUNDUR

    SJMP MAIN

; ----------------------------------------------------------
; Tampilkan COUNT, kurangi 1 tiap detik sampai 0
; ----------------------------------------------------------
HITUNG_MUNDUR:
    ACALL DELAY_1S
    DJNZ COUNT,HITUNG_MUNDUR
    RET

; ----------------------------------------------------------
; 1 detik = 100 x REFRESH (tiap REFRESH = 2 x 5 ms = 10 ms)
; ----------------------------------------------------------
DELAY_1S:
    MOV R3,#100
TICK:
    ACALL REFRESH
    DJNZ R3,TICK
    RET

; ----------------------------------------------------------
; Multiplex 2 digit
; ----------------------------------------------------------
REFRESH:
    MOV A,COUNT
    MOV B,#10
    DIV AB              ; A = puluhan, B = satuan
    MOV TENS,A
    MOV UNITS,B
    MOV DPTR,#TABEL7SEG

    MOV A,TENS          ; digit puluhan
    MOVC A,@A+DPTR
    MOV P0,A
    CLR P3.4
    ACALL DELAY_5MS
    SETB P3.4

    MOV A,UNITS         ; digit satuan
    MOVC A,@A+DPTR
    MOV P0,A
    CLR P3.5
    ACALL DELAY_5MS
    SETB P3.5
    RET

; ----------------------------------------------------------
; Delay 5 ms (Timer0, 12 MHz): 65536 - 5000 = 60536 = EC78H
; ----------------------------------------------------------
DELAY_5MS:
    CLR TR0
    CLR TF0
    MOV TH0,#0ECH
    MOV TL0,#78H
    SETB TR0
WAIT:
    JNB TF0,WAIT
    CLR TR0
    CLR TF0
    RET

TABEL7SEG:
    DB 3FH   ; 0
    DB 06H   ; 1
    DB 5BH   ; 2
    DB 4FH   ; 3
    DB 66H   ; 4
    DB 6DH   ; 5
    DB 7DH   ; 6
    DB 07H   ; 7
    DB 7FH   ; 8
    DB 6FH   ; 9

END