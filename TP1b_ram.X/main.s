; LED LD0 PORT 11 / RC0 ANC0
; LED LD1 PORT 12 / RC1 ANC1 / CCP2
; LED LD2 PORT 13 / RC2 ANC2 / CCP1
; LED LD3 PORT 14 / RC3 ANC3 / SCK1 / SCL1
; LED LD4 PORT 15 / RC4 ANC4 / SDI1 SDA1
; LED LD5 PORT 16 / RC5 ANC5 
; LED LD6 PORT 17 / RC6 ANC6 / TX1
; LED LD7 PORT 18 / RC7 ANC7 / RX1
    
; Un tour de loop dure forcément x temps donc si on veut attendre y temps, il suffit d'aller à une valeur de l'octet.
; 0000 0001 = 1 tour de loop
; 0000 0011 = 3 tours de loop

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
    
    clrf LATC
    
    bcf LATC, 0 ;Mise à l'état bas de PORTC0
    bcf LATC, 1
    bcf LATC, 2
    bcf LATC, 3
    bcf LATC, 4
    bcf LATC, 5
    bcf LATC, 6
    bcf LATC, 7 ;Mise à l'état bas de PORTC7
    
    incr_L equ 0x20
    incr_H equ 0x21
 
    goto main

main:
    movlw 0
    movwf incr_L ;incr_L = 0 (octet faible)
    
    movlw 0
    movwf incr_H ;incr_H = 0 (octet fort)
    
    goto loop

loop:
    ; Boucle infinie
    incf  incr_L, f
    btfsc STATUS, 0 ;si Carry = 1
    incf  incr_H, f
    
    btfsc incr_H, 0 ;si bit0 de octet fort = 1
    call  allumer_led_0 ;alors allumer led0
    btfss incr_H, 0 ;si bit0 de octet fort = 0
    call  eteindre_led_0 ;alors eteindre led0

    btfsc incr_H, 1
    call  allumer_led_1
    btfss incr_H, 1
    call  eteindre_led_1

    btfsc incr_H, 2
    call  allumer_led_2
    btfss incr_H, 2
    call  eteindre_led_2

    btfsc incr_H, 3
    call  allumer_led_3
    btfss incr_H, 3
    call  eteindre_led_3

    btfsc incr_H, 4
    call  allumer_led_4
    btfss incr_H, 4
    call  eteindre_led_4

    btfsc incr_H, 5
    call  allumer_led_5
    btfss incr_H, 5
    call  eteindre_led_5

    btfsc incr_H, 6
    call  allumer_led_6
    btfss incr_H, 6
    call  eteindre_led_6

    btfsc incr_H, 7
    call  allumer_led_7
    btfss incr_H, 7
    call  eteindre_led_7
    
    goto loop

; routines pour allumer les LEDs    
allumer_led_0:
	bsf LATC, 0
	return
	
allumer_led_1:
	bsf LATC, 1
	return

allumer_led_2:
	bsf LATC, 2
	return
	
allumer_led_3:
	bsf LATC, 3
	return
	
allumer_led_4:
	bsf LATC, 4
	return
	
allumer_led_5:
	bsf LATC, 5
	return
	
allumer_led_6:
	bsf LATC, 6
	return
	
allumer_led_7:
	bsf LATC, 7
	return
	
; routines pour eteindre les LEDs 	
eteindre_led_0:
	bcf LATC, 0
	return
	
eteindre_led_1:
	bcf LATC, 1
	return

eteindre_led_2:
	bcf LATC, 2
	return
	
eteindre_led_3:
	bcf LATC, 3
	return
	
eteindre_led_4:
	bcf LATC, 4
	return
	
eteindre_led_5:
	bcf LATC, 5
	return
	
eteindre_led_6:
	bcf LATC, 6
	return
	
eteindre_led_7:
	bcf LATC, 7
	return

; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end