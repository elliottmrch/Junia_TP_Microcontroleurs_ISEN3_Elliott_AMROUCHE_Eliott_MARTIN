; CMD_MATRIX PIN 26 / RB5 ANB5 
    
; On observe donc à l'oscilloscope un signal rectangulaire avce une période qui difère, générée à partir 
; de la broche LED_MATRIX. en contre parti nous avons du modifié notre clk source sélection MFINTOSC (31khz).
; Nous avons également du modifié notre valeur de PR2 initialement initié à 39 et maintenant égal à 8.
; De plus nous avons utilisé un prescaler de 1:32
    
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

    goto loop

loop:
    banksel PIR4
    btfss PIR4, 1
    goto loop

    bcf PIR4, 1
    
    btg LATB, 5
    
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
    retfie
    
Low_ISR:  
    retfie
     
end