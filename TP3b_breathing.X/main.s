PROCESSOR 18F25K40
#include <xc.inc>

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
    
    ;LED
    bcf TRISC, 0
    bcf LATC, 0
    
    ; Timer2 4ms
    clrf T2TMR
    
    movlw 249
    movwf T2PR
    
    movlw 0b11110001 ; 1(Enable) 111(Prescale 128) 0001(Postscaler 1:2)
    movwf T2CON
    
    movlw 0b00000001 ;0000 0001(Fosc/4)
    movwf T2CLKCON
    
    ;PWM3
    movlw 0b00000000 ;on commence à 0%
    movwf PWM3DCH
    clrf PWM3DCL
    
    movlw 0b10000000
    movwf PWM3CON
    
    ;PPS
    banksel RC0PPS
    movlw 0x07
    movwf RC0PPS
    
    ;Interuption
    banksel PIE0
    bsf INTCON, 5 ; mode avec prio
    bsf INTCON, 7 ; prio high
    
    ;Interuption Timer2
    bsf PIE4, 1
    bcf PIR4, 1
    bsf IPR4, 1 ;high prio
    
    sens equ 0x20
    clrf sens
    
    goto loop

loop:
    ; Boucle infinie
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    banksel PIR4
    bcf PIR4, 1
    
    btfsc sens, 0
    goto down
 
up:
    incf PWM3DCH, f
    movf PWM3DCH, W
    sublw 250
    btfsc STATUS, 2
    bsf sens, 0
    retfie

down:
    decf PWM3DCH, f
    btfsc STATUS, 2
    bcf sens, 0
    retfie
    
Low_ISR:  
    retfie
     
end