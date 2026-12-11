PROCESSOR 18F25K40
#include <xc.inc>

; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog    timer
    
PSECT   code, abs
   
; Vecteur de reset =============================================================
org     0x000
goto init 
   
; Vecteur d'interruption haute priorite ========================================
org     0x008
goto High_ISR 

; Vecteur d'interruption basse priorite ========================================
org     0x018
goto Low_ISR 

; Programme principal ==========================================================
org 0x100   

init:
    ; Initialisation    
    cible equ 0x20
    prec  equ 0x23

    movlw 0
    movwf cible
    movlw 0xFF
    movwf prec

    bcf TRISB, 4

    bsf TRISA, 6
    banksel ANSELA
    bcf ANSELA, 6

    clrf T2TMR
    movlw 199
    movwf T2PR
    movlw 0b00000001
    movwf T2CLKCON
    movlw 0b11110000
    movwf T2CON

    clrf CCPR1H
    clrf CCPR1L
    movlw 0b10011100
    movwf CCP1CON

    banksel RB4PPS
    movlw 0x05
    movwf RB4PPS

    movlw 124
    movwf TMR0H
    clrf TMR0L
    movlw 0b01011000
    movwf T0CON1
    movlw 0b10000100
    movwf T0CON0

    banksel PIE0
    bcf PIR0, 5
    bsf IPR0, 5
    bsf PIE0, 5
    bsf INTCON, 5
    bsf INTCON, 7

    goto loop

loop:
    ; Boucle infinie
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    banksel PIR0
    bcf PIR0, 5

rampe:
    movf CCPR1H, 0
    subwf cible, 0
    btfsc STATUS, 2
    goto test_bp1
    btfss STATUS, 0
    goto baisser
    incf CCPR1H, 1
    goto test_bp1

baisser:
    decf CCPR1H, 1

test_bp1:
    btfsc PORTA, 6
    goto fin_isr
    btfss prec, 6
    goto fin_isr
    movlw 50
    addwf cible, 1

fin_isr:
    movf PORTA, 0
    movwf prec
    retfie
    
Low_ISR:  
    retfie
     
end