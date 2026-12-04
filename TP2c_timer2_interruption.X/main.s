; CMD_MATRIX PIN 26 / RB5 ANB5
   
; Cette fois, nous observons, une variation de période bien plus faible, voir nul.
; Cela est du à l'utilisation d'interuuption, qui nous permet de nous détacher
; de la dépendence du temps d'execution de la loop.

PROCESSOR 18F25K40
#include <xc.inc>

; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog timer
	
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
    call init_LED_MATRIX
    call init_Timer2
    
    banksel PIE4
    bsf INTCON, 7
    bsf INTCON, 5
    bsf PIE4, 1
    bcf PIR4, 1
    bsf IPR4, 1

    goto loop

loop:
    goto loop
    
init_LED_MATRIX:
    bcf TRISB, 5 ; PORTB5 est une sortie
    bcf LATB, 5
    return

init_Timer2:
    clrf T2TMR
    
    movlw 8
    movwf T2PR
    
    movlw 0b10110001 ; 1011 0001
    movwf T2CON
    
    movlw 0b00000101 ;0000 0101
    movwf T2CLKCON
    
    return
    
; Routines d'interruption ======================================================    
High_ISR:
    banksel PIR4
    bcf PIR4, 1
    btg LATB, 5
    retfie
    
Low_ISR:  
    retfie
     
end