

TR_0 	 BIT 	 08CH ; // Timer 0 Run Control Bit 
TF_0 	 BIT 	 08DH ; // Timer 0 Overflow Flag 
TH_0 	 DATA 	 08CH ; // Timer 0 High Byte Register 
TL_0 	 DATA 	 08AH ; // Timer 0 Low Byte Register 
TR_1 	 BIT 	 08EH ; // Timer 1 Run Control Bit 
TF_1 	 BIT 	 08FH ; // Timer 1 Overflow Flag 
TH_1 	 DATA 	 08DH ; // Timer 1 High Byte Register 
TL_1 	 DATA 	 08BH ; // Timer 1 Low Byte Register 

 CW 	 BIT 	P2.4 ; // if HIGH, Motor Clock Wi Output Pin  
 CCW 	 BIT 	P2.4 ; // if HIGH, Motor Counter Clock wise Output Pin 


VD1		BIT		P1.0
VD2		BIT		P1.1

RE_EN	BIT	P1.2	; AP_EN, KP_EN
RF_RW	BIT 		P1.3
DATA_P0 	DATA	P0
PB1		BIT		P1.4
PB2		BIT		P1.5
KP_RW	BIT		P1.6
KP_CD	BIT		P1.7
AP1		BIT		P2.0
AP2 	BIT		P2.1

GL  		BIT 		P2.2
RL 		BIT 		P2.3

RS 		BIT 		P2.6
LCD_EN		BIT    P2.7




ORG 0000H


ORG 0013H ; Interrupt 1 vector

LJMP EMERGENCY



ORG 00100H

MOV TMOD 00010010B

;///////////////////////////////////////// MAIN PROGRAM //////////////////////////////////////

MAIN:

ACALL 	GET_DATA
ACALL 	CALCULATE_COUNT
ACALL 	CHECK_LOGIC_MISMATCH
ACALL	CHECK_VEHICLE_PRESENCE
ACALL	BEGIN_PROCESS

SJMP	MAIN

;////////////////////////////////////// MAIN ENDS ///////////////////////////////////////////////


;///////////////////////////////// GET DATA FROM EXIT GATE  ///////////////////////////////

GET_DATA:





;////////////////////////////////// CALCULATING VEHICLE COUNT /////////////////////////////////

CALCULATE_COUNT:





; //////////////////////////////////////////////  CHECKING LOGIC MISMATCH ///////////////////////////////////

CHECK_LOGIC_MISMATCH:

JNB	VD2, WARNING_1
RET

; ////////////////////////////////////////////  CHECKING VEHICLE PRESENCE //////////////////////////////

VD1_CHECK:
    JB VD1, VD1_WAIT   ; If VD1 is 1, wait for it to go low
    SJMP PERFORM_TASK  ; If VD1 is 0, perform the task

VD1_WAIT:
    ACALL DELAY        ; Add a delay to debounce VD1 signal
    JB VD1, VD1_WAIT   ; Continue looping while VD1 is 1
    SJMP START         ; Restart the process if VD1 changes again

PERFORM_TASK:
    ACALL DETECTED     ; Display "Vehicle Detected"
    CALL 4100H         ; Clear display
    ; Add further operations for vehicle processing
    SJMP START         ; Restart the process

;/////////////////////////////////////// MAIN PROCESS  /////////////////////////////////////////////////////

ACALL		ENABLE_DEVICES
ACALL 		DISPLAY_SLOTS
ACALL		TAKE_USER_INPUT 



;///////////////////////////////////////// MAIN PROCESS ENDS /////////////////////////////////////////


;//////////////////////////////////////////////  ENABLE DEVICES //////////////////////////////////


ENABLE_DEVICES:

CLR		GL
CLR		RF_EN
SETB		LCD_EN ; LCD WILL NOT LATCH THE INPUT FROM KP AND RF

RET


;//////////////////////////////////////// LCD DISPLAY  //////////////////////////////////////


; uSE THIS TO SEND DATA FROM LOOKUP TABLE-  
	;MOV DPTR,#DATA
	;R5, #CHAR_COUNT

SEND_DATA:
	SETB	RF_EN
	MOV	A, 01H
	ACALL	COMWRT
D1:	CLR	A
	MOVC	A, @A+DPTR
	ACALL	DATAWRT
	ACALL	DELAY_SMALL
	INC	DPTR
	DJNZ	R5, D1
	CLR 	A
	CLR	RF_EN
RET
	


;USE MOV A, 01H	AND SEND COMMAND TO CLR DISPLAY

COMWRT:
MOV	P0, A
CLR	RS
CLR	LCD, EN
ACALL	DELAY_SMALL
SETB	LCD_EN
RET


; MOV DATA TO A TO SEND IT TO DISPLAY. THE USE FOLLOWING SUBROUTINE. 

DATAWRT:
MOV	P0, A
SETB 	RS
CLR	LCD_EN
ACALL	DELAY_SMALL
SETB	LCD_EN
RET



; //////////////////////// DISPLAY MESSAGES ////////////////////////
DETECTED:
    CALL 4100H
    MOV DPTR, #7215H   ; Address of "Vehicle Detected"
    MOV R2, #16
    ACALL LCD
RET

VALIDATED:
    CALL 4100H
    MOV DPTR, #7233H   ; Address of "Card Validated"
    MOV R2, #14
    ACALL LCD
RET

UPDATED:
    CALL 4100H
    MOV DPTR, #7250H   ; Address of "Slot Updated"
    MOV R2, #12
    ACALL LCD
RET










;//////////////////////////////////////// LCD DISPLAY ENDS //////////////////////////////////////



;///////////////////// DATA INPUT AND VERIFICATION PROCESS //////////////////

DATA_INPUT:

ACALL	CHECK_KP_INPUT
ACALL	CHECK_RFID_INPUT

RET







;//////////////////////////////////////// KEYPAD  //////////////////////////////////////


;////// WE CALL THIS TO CHECK KP VALUE /////////////

CHECK_KP_INPUT:

JB	KP_CD, KP_COMMAND
JNB	KP_CD, KP_DATA

RET



;////// WE LOOP BACK EACH TIME TO CHECK_KP_INPUT TO CHECK THE INPUT //////////////

KP_COMMAND:
	JB	KP_RW, CHECK_KP_INPUT ; CONTINUOUSLY CHECK RW SIGNAL TO LATCH THE DATA SEND FROM KP
	MOV	A, P0
	CJNE	A, #01H, DATA_CLEAR ; CLEAR THE DATA IN 0AFH
	CJNE	A, #02H, DATA_VERIFY ; ENTER BUTTON IN KEYPAD. PRESSING THIS WILL START THE VERIFICATION PROCESS
	SJMP	CHECK_KP_INPUT



KP_DATA:

	MOV	R2,#02
	MOV	R3, #0A0H ; WHERE 1ST DATA BYTE IS STORED
KPD1:	JB	KP_RW, CHECK_KP_INPUT
	MOV	A, P0
	MOV	@R3, A
	INC	R3
	DJNZ	R2, KPD1 ; LOOP BACK TO GET NEXT VALUE
	SJMP	CHECK_KP_INPUT
	


	
		
	
 
	

;//////////////////////////////////////// KEYPAD ENDS //////////////////////////////////////




;///////////////// RFID BEGINS HERE ////////////////////////




;////// WE CALL THIS TO CHECK RFID VALUE /////////////

CHECK_RFID_INPUT:
	MOV	R2,#03
	MOV	R3, #0A0H ; WHERE 1ST DATA BYTE IS STORED
RF1:	JNB	RF_RW, RF_STORE

RET



;////// WE LOOP BACK EACH TIME TO CHECK_KP_INPUT TO CHECK THE INPUT //////////////

RF_STORE: 	
	

	
	MOV	A, P0
	CJNE	A, 02H, DATA_VERIFY	; THE RFID SENDS LAST BYTE AS 02H TO START THE VERIFY DATA PROCESS
	MOV	@R3, A
	JB	RF_RW, RF2
RF2:	INC	R3
	
	DJNZ	R2, RF1 ; LOOP BACK TO GET NEXT VALUE
	SJMP	CHECK_RFID_INPUT






;////////////////////// RFID ENDS ///////////////////////


;////////////// DATA MANIPULATION PROCESSES  ///////////////////



DATA_CLEAR:

	MOV	0A0H, #00H
	MOV	0A1H, #00H
	MOV	0A2H, #00H
	SJMP	DATA_INPUT


DATA_VERIFY:
    MOV DPTR, #1100H   ; User database location
    CLR A
    MOV R6, #09H       ; Number of entries in the database
V1:
    MOVC A, @A+DPTR    ; Compare input with database
    CJNE A, 0A0H, V3
    INC DPTR
    DJNZ R6, V1
    ACALL ACCESS_DENIED
V3:
RET






; /////////////////////////// DATA ENTER AND VERIFICATION PROCESS ENDS HERE //////////////////




; //////////////////////// MOTOR CONTROL ////////////////////////
OPEN_GATE:
    CLR CW
    SETB CCW
    ACALL DELAY_1S
    SETB CW
    CLR CCW
RET






CLOSE_GATE:
    CLR CCW
    SETB CW
    ACALL DELAY_1S
    SETB CCW
    CLR CW
RET









;///////////////////////////////  DELAYS ///////////////////////////


DELAY_SMALL:
	MOV	R7, #250
HERE2:	MOV	R6, #255
HERE:	DJNZ	R6, HERE
	DJNZ	R7, HERE2
RET



DELAY_1S:
    MOV R6, #100
W1:
    ACALL DELAY_50MS
    DJNZ R6, W1
RET

DELAY_50MS:
    CLR TF0
    MOV TH0, #03CH
    MOV TL0, #0B0H
    SETB TR0
WAIT:
    JNB TF0, WAIT
    CLR TR0
    CLR TF0
RET



;///////////////////////////// DELAYS ENDS ///////////////////////


; //////////////////////// LOOKUP TABLE ////////////////////////
ORG 1015H
DB 'VEHICLE DETECTED' ; 16 characters
ORG 1033H
DB 'CARD VALIDATED'   ; 14 characters
ORG 1050H
DB 'SLOT UPDATED'     ; 12 characters

; User database
ORG 1100H	; Category A
DB 01H, 02H, 03H, 05H, 06H, 07H, 08H

ORG 1200H	; Category B
DB 01H, 02H, 03H, 05H, 06H, 07H, 08H

ORG 1300H	; Category C
DB 01H, 02H, 03H, 05H, 06H, 07H, 08H

ORG 1500H	; Category D
DB 01H, 02H, 03H, 05H, 06H, 07H, 08H

ORG 1600H	; Category E
DB 01H, 02H, 03H, 05H, 06H, 07H, 08H



END







