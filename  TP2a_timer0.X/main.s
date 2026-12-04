; LED LDM1 PIN 25 / RB4 ANB4
    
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
    bcf TRISB, 4    ; PORTB4 est une sortie
    bcf LATB, 4     ; eteint la LED

    movlw 255
    movwf TMR0H     ; seuil du compteur
    clrf  TMR0L     ; compteur a 0

    movlw 0x5F      ; 010(Fosc) 1(Async) 1111(prescaler 32768)
    movwf T0CON1

    movlw 0x80      ; 1(enable) 0(-) 0(output bit) 0(8 bits) 0000(postscaler 0)
    movwf T0CON0

    goto loop

loop:
    banksel PIR0
    btfss PIR0, 5
    goto loop

    bcf PIR0, 5
    
    btg LATB, 4
    
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end