; B0 BP0 PIN 9 / RA7
; B1 BP1 PIN 10 / RA6

; 1 si bouton laché
; 0 si bouton appuyé
    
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
    bcf TRISC, 0 ; PORTC0 est une sortie
    bcf TRISC, 1 ; PORTC1 est une sortie
    bcf TRISC, 2 ; PORTC2 est une sortie
    bcf TRISC, 3 ; PORTC3 est une sortie
    bcf TRISC, 4 ; PORTC4 est une sortie
    bcf TRISC, 5 ; PORTC5 est une sortie
    bcf TRISC, 6 ; PORTC6 est une sortie
    bcf TRISC, 7 ; PORTC7 est une sortie
    
    clrf TRISC
    clrf LATC
    
    bsf TRISA, 6 ; PORTA6 est une entrée
    bsf TRISA, 7 ; PORTA7 est une entrée
    
    banksel ANSELA
    bcf ANSELA, 6 ;RA6 en numérique
    bcf ANSELA, 7
    
    incr_L equ 0x20
    incr_H equ 0x21
    sens   equ 0x22 ; 0 = vers LED7, 1 = vers LED0
    motif  equ 0x23 ; LED allumée
    
    goto main
    
main:
    movlw 0
    movwf incr_L
    
    movlw 0
    movwf incr_H
    
    movlw 0
    movwf sens

    movlw 1
    movwf motif ;LED0 allumé au depart 0000 0001
    movwf LATC

    goto loop

loop:
    ; Boucle infinie
    btfss PORTA, 7 ;si B0 appuyé
    bcf sens, 0 ;alors sens = 0
    btfss PORTA, 6 ;si B1 appuyé
    bsf sens, 0 ;alors sens = 1
    
    incf  incr_L, f
    btfsc STATUS, 0 ;si Carry = 1
    incf  incr_H, f
    
    btfss STATUS, 0 ;si Carry = 0
    goto loop
    
    btfss sens, 0
    rlncf motif, 1
    btfsc sens, 0
    rrncf motif, 1
    
    movf  motif, W
    movwf LATC
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end