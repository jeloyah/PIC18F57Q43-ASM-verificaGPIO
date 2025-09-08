#include <xc.inc>


PSECT var,class=RAM,space=SPACE_DATA,noexec
  
Time1: DS 1
Time2: DS 1
Time3: DS 1
    
PSECT resetVect,class=CODE,space=SPACE_CODE,reloc=2
resetVect:
    
    
    goto main	; Goto main program

    

PSECT code,class=CODE,space=SPACE_CODE,reloc=2
main:
    
    call GPIO_Config ; Call subroutine to config GPIO
    
Start:
     
    movlw 70h
    cpfseq PORTD,1  ; is switch on RB7 closed?
    goto Is_Seq2    ; No, test next switch
    call Seq1	    ; Yes, go to Sequence 1
    goto Start
    
Is_Seq2:
    movlw 0B0h
    cpfseq PORTD,1  ; is switch on RB6 closed?
    goto Is_Seq3    ; No, test next switch
    call Seq2	    ; Yes, go to Sequence 2
    goto Start
    
Is_Seq3:
    movlw 0D0h
    cpfseq PORTD,1  ; is switch on RB5 closed?
    goto Is_Seq4    ; No, test next switch
    call Seq3	    ; Yes, go to Sequence 3
    goto Start
    
Is_Seq4:
    movlw 0E0h
    cpfseq PORTD,1  ; is switch on RB4 closed?
    goto Start	    ; No, test next switch
    call Seq4	    ; Yes, go to Sequence 4
    goto Start

Seq1:
    movlw 0F0h	    ; RF7 on, RF6 on, RF5 on, RF4 on
    movwf LATF,1 
    call Delay
    
    movlw 00h	    ; RF7 off; RF6 off, RF5 off, RF4 off
    movwf LATF,1 
    call Delay
    
    return
    
Seq2:
    movlw 0A0h	    ; RF7 on, RF6 off, RF5 on, RF4 off
    movwf LATF,1 
    call Delay
    
    movlw 50h	    ; RF7 off, RF6 on, RF5 off, RF4 on
    movwf LATF,1 
    call Delay

    return
    
Seq3:
    movlw 90h	    ; RF7 on, RF6 off, RF5 off, RF4 on
    movwf LATF,1 
    call Delay
    
    movlw 60h	    ; RF7 off, RF6 on, RF5 on, RF4 off
    movwf LATF,1 
    call Delay
    return
    
Seq4:    
    movlw 80h	    ; RF7 on, RF6 off, RF5 off, RF4 off
    movwf LATF,1 
    call Delay
    
    movlw 10h	    ; RF7 off, RF6 off, RF5 off, RF4 on
    movwf LATF,1 
    call Delay


    return
        
here:
    goto here	     ; End program
    
GPIO_Config:
    movlb 4	    ; Bank 4 (SFRs are located in bank 4)
    
    movlw 00h	    ; Load working register with 00h
    movwf PORTA,1   ; Clear portA input register
    movwf PORTB,1   ; Clear portB input register
    movwf PORTC,1   ; Clear portC input register
    movwf PORTD,1   ; Clear portD input register
    movwf PORTE,1   ; Clear portE input register
    movwf PORTF,1   ; Clear portF input register
    
    movlw 00h	    ; Load working register with 00h
    movwf LATA,1    ; Clear portA output register
    movwf LATC,1    ; Clear portC output register
    movwf LATD,1    ; Clear portD output register
    movwf LATE,1    ; Clear portE output register
    movwf LATF,1    ; Clear portF output register

    movlw 00h	    ; Load working register with 00h
    movwf ANSELA,1  ; Enable portA as digital 
    movwf ANSELB,1  ; Enable portB as digital 
    movwf ANSELC,1  ; Enable portC as digital 
    movwf ANSELD,1  ; Enable portD as digital 
    movwf ANSELE,1  ; Enable portE as digital 
    movwf ANSELF,1  ; Enable portF as digital
       
    movlw 00h	    ; Load working register with 00h
    movwf TRISA,1   ; PORTA configured as output (not used)

    movlw 00h	    ; Load working register with 00h
    movwf TRISC,1   ; PORTC configured as output (not used)
   
    movlw 0F0h	    ; Load working register with F0h
    movwf TRISD,1   ; RD7:RD4 configured as input; RD3:RD0 as outputs (not used)    
    
    movlw 00h	    ; Load working register with 00h
    movwf TRISE,1   ; PORTE configured as output (not used)
    
    movlw 00h	    ; Load working register with 00h
    movwf TRISF,1   ; RF3 configured as output; RF7:RF4 and RF2:RF0 as outputs (not used)
       
    movlw 00h	    ; Load working register with 00h
    movwf WPUA,1    ; Rpull-up on portA disabled
    movwf WPUB,1    ; Rpull-up on portB disabled
    movwf WPUC,1    ; Rpull-up on portC disabled
    
    movlw 0F0h	    ; Load working register with F0h
    movwf WPUD,1    ; Rpull-up enabled on RD7:RD4; pull-ups on RD3:RD0 disabled
    
    movwf WPUE,1    ; Rpull-up on portE disabled
    movwf WPUF,1    ; Rpull-up on portF disabled
    
    return	    ; Return from subroutine
    
Delay:
    movlb 06h       ; Bank 6
      
    movlw 7Fh       
    movwf Time1,1   ; Store 7Fh in Time1
    
Decre_Time1:
    dcfsnz Time1,1,1 ; Decrement Time1, end if = 0
    goto Delay_end
    
    movlw 0FFh       ; Store FFh in Time2
    movwf Time2,1
    
Decre_Time2:
    decfsz Time2,1,1 ; Decrement Time2, skip if = 0
    goto Decre_Time2       
    goto Decre_Time1 ; Repeat

Delay_end:    
    movlb 4
    return            ; Return to main program
    
END resetVect      
