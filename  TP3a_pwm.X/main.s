PROCESSOR 18F25K40
#include <xc.inc>
    
;pour pouvoir recommit avec le bon message

; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog	timer
	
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
    
    ; Timer2
    clrf T2TMR
    
    movlw 249
    movwf T2PR
    
    movlw 0b11110000 ; 1(Enable) 111(Prescale 128) 0000(Postscaler 1)
    movwf T2CON
    
    movlw 0b00000001 ;0000 0001(Fosc/4)
    movwf T2CLKCON
    
    ;PWM3
    movlw 0b00110010
    movwf PWM3DCH
    clrf PWM3DCL
    
    movlw 0b10000000
    movwf PWM3CON
    
    banksel RC0PPS
    movlw 0x07
    movwf RC0PPS
    bcf TRISC, 0
    
    goto loop

loop:
    ; Boucle infinie
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end