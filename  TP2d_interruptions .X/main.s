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
    clrf TRISC ; Toutes les LEDs PORTC sont des sorties
    clrf LATC ; On les eteints toutes
    
    bcf TRISB, 4 ; PORTB4 est une sortie
    bcf LATB, 4 ; eteint la LED
    
    ; Timer0 (Clignotemet)
    movlw 249
    movwf TMR0H ; seuil du compteur
    clrf  TMR0L ; compteur a 0

    movlw 0b01011100 ; 010(Fosc) 1(Async) 1100(prescaler 4096)
    movwf T0CON1

    movlw 0b10001001 ; 1(enable) 0(-) 0(output bit) 0(8 bits) 1001(postscaler 10)
    movwf T0CON0
    
    ; Timer2 (Chenillard)
    clrf T2TMR
    
    movlw 249
    movwf T2PR
    
    movlw 0b11011001 ; 1(Enable) 101(Prescale 32) 1001(Postscaler 10)
    movwf T2CON
    
    movlw 0b00000001 ;0000 0001(Fosc/4)
    movwf T2CLKCON

    ;Interuption
    banksel PIE0
    bsf INTCON, 5 ; mode avec prio
    bsf INTCON, 7 ; prio high
    bsf INTCON, 6 ; prio low
    
    ;Interuption Timer0
    bsf PIE0, 5
    bcf PIR0, 5
    bcf IPR0, 5 ;low prio
    
    ;Interuption Timer2
    bsf PIE4, 1
    bcf PIR4, 1
    bsf IPR4, 1 ;high prio
    
    compteur equ 0x20
    movlw 25
    movwf compteur
    
    motif equ 0x21
    movlw 0xb00000001
    movwf motif
    
    goto loop

loop:
    ; Boucle infinie
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    banksel PIR4
    bcf PIR4, 1

    decf compteur, f
    btfss STATUS, 2 ; if Z=0
    retfie

    movlw 25
    movwf compteur
    
    rlncf motif, 1
    movf motif, W
    movwf LATC
    retfie
    
Low_ISR:
    banksel PIR0
    bcf PIR0, 5
    btg LATB, 4
    retfie
     
end