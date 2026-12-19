; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                   CONECTANDO O PIC - RECURSOS AVANÇADOS                 *
; *                               EXEMPLO 4                                 *
; *                                                                         *
; *                NICOLÁS CÉSAR LAVINIA e DAVID JOSÉ DE SOUZA              *
; *                                                                         *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *   VERSÃO : 2.0                                                          *
; *     DATA : 24/02/2003                                                   *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                             DESCRIÇÃO GERAL                             *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTE EXEMPLO FOI ELABORADO PARA EXPLICAR O FUNCIONAMENTO DO MÓDULO DE
;  CONVERSÃO ANALÓGICO DIGITAL INTERNO DO PIC. É CONVERTIDO O VALOR ANALÓGICO
;  PRESENTE NO PINO RA2 DO MICROCONTROLADOR, SENDO QUE ESTE VALOR PODE SER
;  ALTERADO ATRAVÉS DO POTENCIÔMETRO P2 DA PLACA MCLAB2. O VALOR DA CONVERSÃO
;  A/D É AJUSTADO NUMA ESCALA DE 0 À 5V E MOSTRADO NO LCD.
;  FORAM UTILIZADAS ROTINAS DE MULTIPLICAÇÃO DE 8x8 E DIVISÃO DE 16x16. ESTAS
;  ROTINAS FORAM RETIRADAS DE APLICATION NOTES DA PRÓPRIA MICROCHIP.
;
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                         CONFIGURAÇÕES PARA GRAVAÇÃO                     *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

	config FOSC = XT, WDTE = ON, PWRTE = ON, BOREN = OFF, LVP = OFF, CPD = OFF, WRT = OFF, CP = OFF, DEBUG = OFF

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                            DEFINIÇÃO DAS VARIÁVEIS                      *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTE BLOCO DE VARIÁVEIS ESTÁ LOCALIZADO LOGO NO INÍCIO DO BANCO 0


ACCaHI EQU 0x20 ; ACUMULADOR a DE 16 BITS UTILIZADO
ACCaLO EQU 0x21 ; NA ROTINA DE DIVISÃO

ACCbHI EQU 0x22 ; ACUMULADOR b DE 16 BITS UTILIZADO
ACCbLO EQU 0x23 ; NA ROTINA DE DIVISÃO

ACCcHI EQU 0x24 ; ACUMULADOR c DE 16 BITS UTILIZADO
ACCcLO EQU 0x25 ; NA ROTINA DE DIVISÃO

ACCdHI EQU 0x26 ; ACUMULADOR d DE 16 BITS UTILIZADO
ACCdLO EQU 0x27 ; NA ROTINA DE DIVISÃO

temp EQU 0x28 ; CONTADOR TEMPORÁRIO UTILIZADO
					; NA ROTINA DE DIVISÃO

H_byte EQU 0x29 ; ACUMULADOR DE 16 BITS UTILIZADO
L_byte EQU 0x2A ; P/ RETORNAR O VALOR DA ROTINA
					; DE MULTIPLICAÇÃO

mulplr EQU 0x2B ; OPERADOR P/ ROTINA DE MUTIPLICAÇÃO
mulcnd EQU 0x2C ; OPERADOR P/ ROTINA DE MUTIPLICAÇÃO

TEMPO0 EQU 0x2D
TEMPO1 EQU 0x2E ; TEMPORIZADORES P/ ROTINA DE DELAY

AUX EQU 0x2F ; REGISTRADOR AUXILIAR DE USO GERAL

UNIDADE EQU 0x30 ; ARMAZENA VALOR DA UNIDADE DA TENSÃO
DEZENA EQU 0x31 ; ARMAZENA VALOR DA DEZENA DA TENSÃO


; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                DEFINIÇÃO DAS VARIÁVEIS INTERNAS DO PIC                  *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  O ARQUIVO DE DEFINIÇÕES DO PIC UTILIZADO DEVE SER REFERENCIADO PARA QUE
;  OS NOMES DEFINIDOS PELA MICROCHIP POSSAM SER UTILIZADOS, SEM A NECESSIDADE
;  DE REDIGITAÇÃO.

#include <xc.inc>
#include <pic16f877a.inc>

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                      DEFINIÇÃO DOS BANCOS DE RAM                        *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  OS PSEUDOS-COMANDOS "BANK0" E "BANK1", AQUI DEFINIDOS, AJUDAM A COMUTAR
;  ENTRE OS BANCOS DE MEMÓRIA.

#define BANK1 BSF	STATUS,5
#define BANK0 BCF	STATUS,5

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                           CONSTANTES INTERNAS                           *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  A DEFINIÇÃO DE CONSTANTES FACILITA A PROGRAMAÇÃO E A MANUTENÇÃO.

;  ESTE PROGRAMA NÃO UTILIZA NENHUMA CONSTANTE.

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                    DECLARAÇÃO DOS FLAGs DE SOFTWARE                    *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  A DEFINIÇÃO DE FLAGs AJUDA NA PROGRAMAÇÃO E ECONOMIZA MEMÓRIA RAM.

;  ESTE PROGRAMA NÃO UTILIZA NENHUM FLAG DE USUÁRIO

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                                ENTRADAS                                 *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  AS ENTRADAS DEVEM SER ASSOCIADAS A NOMES PARA FACILITAR A PROGRAMAÇÃO E
;  FUTURAS ALTERAÇÕES DO HARDWARE.

;  ESTE PROGRAMA UTILIZA APENAS UMA ENTRADA P/ O CONVERSOR A/D.
;  ESTA ENTRADA NÃO PRECISA SER DECLARADA, POIS O SOFTWARE NUNCA FAZ
;  REFERÊNCIA A ELA DE FORMA DIRETA, POIS O CANAL A/D A SER CONVERTIDO É
;  SELECIONADO NO REGISTRADOS ADCON0 DE FORMA BINÁRIA E NÃO ATRAVÉS DE
;  DEFINES. PORÉM PARA FACILITAR O ENTENDIMENTO DO HARDWARE VAMOS DECLARAR
;  ESTA ENTRADA NORMALMENTE.

#define CAD_P2 PORTA,1

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                                 SAÍDAS                                  *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  AS SAÍDAS DEVEM SER ASSOCIADAS A NOMES PARA FACILITAR A PROGRAMAÇÃO E
;  FUTURAS ALTERAÇÕES DO HARDWARE.

#define DISPLAY PORTD

#define RS PORTE,0
					; 1 -> DADO
					; 0 -> COMANDO

#define ENABLE PORTE,1
					; ATIVO NA BORDA DE DESCIDA

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                   VETOR DE RESET DO MICROCONTROLADOR                    *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  POSIÇÃO INICIAL PARA EXECUÇÃO DO PROGRAMA

	PSECT code,abs
	ORG	0x0000 ; ENDEREÇO DO VETOR DE RESET
	GOTO	CONFIG_			 ; PULA PARA CONFIG DEVIDO A REGIÃO
					; DESTINADA AS ROTINAS SEGUINTES

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                   ROTINA DE DELAY (DE 1MS ATÉ 256MS)                    *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTA É UMA ROTINA DE DELAY VARIÁVEL, COM DURAÇÃO DE 1MS X O VALOR PASSADO
;  EM WORK (W).

DELAY_MS:
	MOVWF	TEMPO1			 ; CARREGA TEMPO1 (UNIDADES DE MS)
	MOVLW	250
	MOVWF	TEMPO0			 ; CARREGA TEMPO0 (P/ CONTAR 1MS)

	CLRWDT				 ; LIMPA WDT (PERDE TEMPO)
	DECFSZ	TEMPO0,F		 ; FIM DE TEMPO0 ?
	GOTO	$-2			 ; NÃO - VOLTA 2 INSTRUÇÕES
					; SIM - PASSOU-SE 1MS
	DECFSZ	TEMPO1,F		 ; FIM DE TEMPO1 ?
	GOTO	$-6			 ; NÃO - VOLTA 6 INSTRUÇÕES
					; SIM
	RETURN				 ; RETORNA

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *               ROTINA DE ESCRITA DE UM CARACTER NO DISPLAY               *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTA ROTINA ENVIA UM CARACTER PARA O MÓDULO DE LCD. O CARACTER A SER
;  ESCRITO DEVE SER COLOCADO EM WORK (W) ANTES DE CHAMAR A ROTINA.

ESCREVE:
	MOVWF	DISPLAY			 ; ATUALIZA DISPLAY (PORTD)
	NOP				 ; PERDE 1US PARA ESTABILIZAÇÃO
	BSF	ENABLE			 ; ENVIA UM PULSO DE ENABLE AO DISPLAY
	GOTO	$+1			 ; .
	BCF	ENABLE			 ; .

	MOVLW	1
	CALL	DELAY_MS		 ; DELAY DE 1MS
	RETURN				 ; RETORNA

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                                 AJUSTE DECIMAL                          *
; *                W [HEX] =  DEZENA [DEC] ; UNIDADE [DEC]                  *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTA ROTINA RECEBE UM ARGUMENTO PASSADO PELO WORK E RETORNA NAS VARIÁVEIS
;  DEZENA E UNIDADE O NÚMERO BCD CORRESPONDÊNTE AO PARÂMETRO PASSADO.

AJUSTE_DECIMAL:
	MOVWF	AUX			 ; SALVA VALOR A CONVERTER EM AUX
	CLRF	UNIDADE
	CLRF	DEZENA			 ; RESETA REGISTRADORES

	MOVF	AUX,F
	BTFSC	STATUS,2 ; VALOR A CONVERTER = 0 ?
	RETURN				 ; SIM - RETORNA
					; NÃO
	INCF	UNIDADE,F		 ; INCREMENTA UNIDADE

	MOVF	UNIDADE,W
	XORLW	0x0A
	BTFSS	STATUS,2 ; UNIDADE = 10d ?
	GOTO	$+3			 ; NÃO
					; SIM
	CLRF	UNIDADE			 ; RESETA UNIDADE
	INCF	DEZENA,F		 ; INCREMENTA DEZENA

	DECFSZ	AUX,F			 ; FIM DA CONVERSÃO ?
	GOTO	$-8			 ; NÃO - VOLTA P/ CONTINUAR CONVERSÃO
	RETURN				 ; SIM

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                           ROTINA DE DIVISÃO                             *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;****************************************************************************
;                       Double Precision Division
;****************************************************************************
;   Division : ACCb(16 bits) / ACCa(16 bits) -> ACCb(16 bits) with
;                                               Remainder in ACCc (16 bits)
;      (a) Load the Denominator in location ACCaHI & ACCaLO ( 16 bits )
;      (b) Load the Numerator in location ACCbHI & ACCbLO ( 16 bits )
;      (c) CALL D_divF
;      (d) The 16 bit result is in location ACCbHI & ACCbLO
;      (e) The 16 bit Remainder is in locations ACCcHI & ACCcLO
;****************************************************************************

D_divF:
	MOVLW	16
	MOVWF	temp			 ; CARREGA CONTADOR PARA DIVISÃO

	MOVF	ACCbHI,W
	MOVWF	ACCdHI
	MOVF	ACCbLO,W
	MOVWF	ACCdLO			 ; SALVA ACCb EM ACCd

	CLRF	ACCbHI
	CLRF	ACCbLO			 ; LIMPA ACCb

	CLRF	ACCcHI
	CLRF	ACCcLO			 ; LIMPA ACCc

DIV:
	BCF	STATUS,0
	RLF	ACCdLO,F
	RLF	ACCdHI,F
	RLF	ACCcLO,F
	RLF	ACCcHI,F
	MOVF	ACCaHI,W
	SUBWF	ACCcHI,W          	 ;check if a>c
	BTFSS	STATUS,2
	GOTO	NOCHK
	MOVF	ACCaLO,W
	SUBWF	ACCcLO,W		 ;if msb equal then check lsb
NOCHK:
	BTFSS	STATUS,0 ;carry set if c>a
	GOTO	NOGO
	MOVF	ACCaLO,W		 ;c-a into c
	SUBWF	ACCcLO,F
	BTFSS	STATUS,0
	DECF	ACCcHI,F
	MOVF	ACCaHI,W
	SUBWF	ACCcHI,F
	BSF	STATUS,0 ;shift a 1 into b (result)
NOGO:
	RLF	ACCbLO,F
	RLF	ACCbHI,F

	DECFSZ	temp,F			 ; FIM DA DIVISÃO ?
	GOTO	DIV			 ; NÃO - VOLTA P/ DIV
					; SIM
	RETURN				 ; RETORNA


; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                           ROTINA DE MULTIPLICAÇÃO                       *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;****************************************************************************
;                   8x8 Software Multiplier
;               ( Fast Version : Straight Line Code )
;****************************************************************************
;
;   The 16 bit result is stored in 2 bytes
; Before calling the subroutine " mpy ", the multiplier should
; be loaded in location " mulplr ", and the multiplicand in
; " mulcnd " . The 16 bit result is stored in locations
; H_byte & L_byte.
;       Performance :
;                       Program Memory  :  37 locations
;                       # of cycles     :  38
;                       Scratch RAM     :   0 locations
;*******************************************************************

; ********************************************
;  Define a macro for adding & right shifting
; ********************************************

mult    MACRO   bit ; Begin macro

	BTFSC	mulplr,bit
	ADDWF	H_byte,F
	RRF	H_byte,F
	RRF	L_byte,F

	ENDM ; End of macro

; *****************************
;   Begin Multiplier Routine
; *****************************

mpy_F:
	CLRF	H_byte
	CLRF	L_byte
	MOVF	mulcnd,W		 ; move the multiplicand to W reg.
	BCF	STATUS,0 ; Clear carry bit in the status Reg.

	mult    0
	mult    1
	mult    2
	mult    3
	mult    4
	mult    5
	mult    6
	mult    7

	RETURN				 ; RETORNA

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                CONFIGURAÇÕES INICIAIS DE HARDWARE E SOFTWARE            *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  NESTA ROTINA SÃO INICIALIZADAS AS PORTAS DE I/O DO MICROCONTROLADOR E AS
;  CONFIGURAÇÕES DOS REGISTRADORES ESPECIAIS (SFR). A ROTINA INICIALIZA A
;  MÁQUINA E AGUARDA O ESTOURO DO WDT.

CONFIG_:
	CLRF	PORTA			 ; GARANTE TODAS AS SAÍDAS EM ZERO
	CLRF	PORTB
	CLRF	PORTC
	CLRF	PORTD
	CLRF	PORTE

	BANK1				 ; SELECIONA BANCO 1 DA RAM

	MOVLW	0b11111111
	MOVWF	TRISA			 ; CONFIGURA I/O DO PORTA

	MOVLW	0b11111111
	MOVWF	TRISB			 ; CONFIGURA I/O DO PORTB

	MOVLW	0b11111111
	MOVWF	TRISC			 ; CONFIGURA I/O DO PORTC

	MOVLW	0b00000000
	MOVWF	TRISD			 ; CONFIGURA I/O DO PORTD
	MOVLW	0b00000100
	MOVWF	TRISE			 ; CONFIGURA I/O DO PORTE

	MOVLW	0b11011011
	MOVWF	OPTION_REG		 ; CONFIGURA OPTIONS
					; PULL-UPs DESABILITADOS
					; INTER. NA BORDA DE SUBIDA DO RB0
					; TIMER0 INCREM. PELO CICLO DE MÁQUINA
					; WDT   - 1:8
					; TIMER - 1:1
					
	MOVLW	0b00000000		
	MOVWF	INTCON			 ; CONFIGURA INTERRUPÇÕES
					; DESABILITA TODAS AS INTERRUPÇÕES

	MOVLW	0b00000100
	MOVWF	ADCON1			 ; CONFIGURA CONVERSOR A/D
					; RA0, RA1 E RA3 COMO ANALÓGICO
					; RA2, RA4 E RA5 COMO I/O DIGITAL
					; PORTE COMO I/O DIGITAL
					; JUSTIFICADO À ESQUERDA
					; 8 BITS EM ADRESH E 2 BITS EM ADRESL
					; Vref+ = VDD (+5V)
					; Vref- = GND ( 0V)

	BANK0				 ; SELECIONA BANCO 0 DA RAM

	MOVLW	0b01001001
	MOVWF	ADCON0			 ; CONFIGURA CONVERSOR A/D
					; VELOCIDADE -> Fosc/8
					; CANAL 1
					; MÓDULO LIGADO

;  AS INSTRUÇÕES A SEGUIR FAZEM COM QUE O PROGRAMA TRAVE QUANDO HOUVER UM
;  RESET OU POWER-UP, MAS PASSE DIRETO SE O RESET FOR POR WDT. DESTA FORMA,
;  SEMPRE QUE O PIC É LIGADO, O PROGRAMA TRAVA, AGUARDA UM ESTOURO DE WDT
;  E COMEÇA NOVAMENTE. ISTO EVITA PROBLEMAS NO START-UP DO PIC.

	BTFSC	STATUS,4 ; RESET POR ESTOURO DE WATCHDOG TIMER ?
	GOTO	$			 ; NÃO - AGUARDA ESTOURO DO WDT
					; SIM

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                         INICIALIZAÇÃO DA RAM                            *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTA ROTINA IRÁ LIMPAR TODA A RAM DO BANCO 0, INDO DE 0X20 A 0X7F.
;  EM SEGUIDA, AS VARIÁVEIS DE RAM DO PROGRAMA SÃO INICIALIZADAS.

	MOVLW	0x20
	MOVWF	FSR			 ; APONTA O ENDEREÇAMENTO INDIRETO PARA
					; A PRIMEIRA POSIÇÃO DA RAM
LIMPA_RAM:
	CLRF	INDF			 ; LIMPA A POSIÇÃO
	INCF	FSR,F			 ; INCREMENTA O PONTEIRO P/ A PRÓX. POS.
	MOVF	FSR,W
	XORLW	0x80			 ; COMPARA O PONTEIRO COM A ÚLT. POS. +1
	BTFSS	STATUS,2 ; JÁ LIMPOU TODAS AS POSIÇÕES?
	GOTO	LIMPA_RAM		 ; NÃO - LIMPA A PRÓXIMA POSIÇÃO
					; SIM

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *			  CONFIGURAÇÕES INICIAIS DO DISPLAY		    *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; ESTA ROTINA INICIALIZA O DISPLAY P/ COMUNICAÇÃO DE 8 VIAS, DISPLAY PARA 2
; LINHAS, CURSOR APAGADO E DESLOCAMENTO DO CURSOR À DIREITA. 

INICIALIZACAO_DISPLAY:
	BCF	RS			 ; SELECIONA O DISPLAY P/ COMANDOS

	MOVLW	0x30			 ; ESCREVE COMANDO 0X30 PARA
	CALL	ESCREVE			 ; INICIALIZAÇÃO
	MOVLW	3
	CALL	DELAY_MS		 ; DELAY DE 3MS (EXIGIDO PELO DISPLAY)

	MOVLW	0x30			 ; ESCREVE COMANDO 0X30 PARA
	CALL	ESCREVE			 ; INICIALIZAÇÃO

	MOVLW	0x30			 ; ESCREVE COMANDO 0X30 PARA
	CALL	ESCREVE			 ; INICIALIZAÇÃO

	MOVLW	0b00111000		 ; ESCREVE COMANDO PARA
	CALL	ESCREVE			 ; INTERFACE DE 8 VIAS DE DADOS

	MOVLW	0b00000001		 ; ESCREVE COMANDO PARA
	CALL	ESCREVE			 ; LIMPAR TODO O DISPLAY

	MOVLW	1
	CALL	DELAY_MS		 ; DELAY DE 1MS

	MOVLW	0b00001100		 ; ESCREVE COMANDO PARA
	CALL	ESCREVE			 ; LIGAR O DISPLAY SEM CURSOR

	MOVLW	0b00000110		 ; ESCREVE COMANDO PARA INCREM.
	CALL	ESCREVE			 ; AUTOMÁTICO À DIREITA

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *		  ROTINA DE ESCRITA DA TELA PRINCIPAL                     *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  ESTA ROTINA ESCREVE A TELA PRINCIPAL DO PROGRAMA, COM AS FRASES:
;  LINHA 1 - " A/D Int.  (P2) "
;  LINHA 2 - "        Volts   "

	MOVLW	0x81			 ; COMANDO PARA POSICIONAR O CURSOR
	CALL	ESCREVE			 ; LINHA 0 / COLUNA 1

	BSF	RS			 ; SELECIONA O DISPLAY P/ DADOS

					; COMANDOS PARA ESCREVER AS
					; LETRAS DE "A/D Int.  (P2)"
	MOVLW	'A'
	CALL	ESCREVE
	MOVLW	'/'
	CALL	ESCREVE
	MOVLW	'D'
	CALL	ESCREVE
	MOVLW	' '
	CALL	ESCREVE
	MOVLW	'I'
	CALL	ESCREVE
	MOVLW	'n'
	CALL	ESCREVE
	MOVLW	't'
	CALL	ESCREVE
	MOVLW	'.'
	CALL	ESCREVE
	MOVLW	' '
	CALL	ESCREVE
	MOVLW	' '
	CALL	ESCREVE
	MOVLW	'('
	CALL	ESCREVE
	MOVLW	'P'
	CALL	ESCREVE
	MOVLW	'2'
	CALL	ESCREVE
	MOVLW	')'
	CALL	ESCREVE

	BCF	RS			 ; SELECIONA O DISPLAY P/ COMANDOS
	MOVLW	0xC7			 ; COMANDO PARA POSICIONAR O CURSOR
	CALL	ESCREVE			 ; LINHA 1 / COLUNA 7
	BSF	RS			 ; SELECIONA O DISPLAY P/ DADOS
					; COMANDOS PARA ESCREVER AS
					; LETRAS DE "Volts"
	MOVLW	'V'
	CALL	ESCREVE
	MOVLW	'o'
	CALL	ESCREVE
	MOVLW	'l'
	CALL	ESCREVE
	MOVLW	't'
	CALL	ESCREVE
	MOVLW	's'
	CALL	ESCREVE

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                             LOOP PRINCIPAL                              *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;  A ROTINA PRINCIPAL FICA CONVERTENDO O CANAL A/D, CALCULANDO O VALOR EM
;  VOLTS E MOSTRANDO NO DISPLAY.

LOOP:
	CLRWDT				 ; LIMPA WATCHDOG TIMER

	BSF	ADCON0,2 ; INICIA CONVERSÃO A/D
	BTFSC	ADCON0,2 ; FIM DA CONVERSÃO ?
	GOTO	$-1			 ; NÃO - VOLTA 1 INSTRUÇÃO
					; SIM
	MOVF	ADRESH,W		 ; SALVA VALOR DA CONVERSÃO NO WORK
	MOVWF	mulplr			 ; CARREGA WORK EM mulplr

	MOVLW	50
	MOVWF	mulcnd			 ; CARREGA 50d EM mulcnd

	CALL	mpy_F			 ; CHAMA ROTINA DE MULTIPLICAÇÃO

	MOVF	H_byte,W
	MOVWF	ACCbHI			 ; SALVA VALOR DA MULTIPLICAÇÃO
	MOVF	L_byte,W		 ; EM ACCb PARA SER UTILIZADO NA
	MOVWF	ACCbLO			 ; ROTINA DE DIVISÃO

	CLRF	ACCaHI			 ; CARREGA ACCa COM 255d (FUNDO DE
	MOVLW	255			 ; ESCALA DO CONVERSOR A/D)
	MOVWF	ACCaLO			 ; (ESTÃO SENDO UTILIZADOS 8 BITS)

	CALL	D_divF			 ; CHAMA ROTINA DE DIVISÃO

	MOVF	ACCbLO,W		 ; FAZ O AJUSTE DECIMAL PARA
	CALL	AJUSTE_DECIMAL		 ; MOSTRAR NO DISPLAY (LCD)

	BCF	RS			 ; SELECIONA O DISPLAY P/ COMANDOS
	MOVLW	0xC3			 ; COMANDO PARA POSICIONAR O CURSOR
	CALL	ESCREVE			 ; LINHA 1 / COLUNA 3
	BSF	RS			 ; SELECIONA O DISPLAY P/ DADOS

	MOVF	DEZENA,W
	ADDLW	0x30			 ; CONVERTE BCD DA DEZENA EM ASCII
	CALL	ESCREVE			 ; ENVIA AO LCD

	MOVLW	','
	CALL	ESCREVE			 ; ESCREVE UMA VIRGULA NO LCD

	MOVF	UNIDADE,W
	ADDLW	0x30			 ; CONVERTE BCD DA UNIDADE EM ASCII
	CALL	ESCREVE			 ; ENVIA AO LCD

	GOTO	LOOP			 ; VOLTA PARA LOOP

; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; *                              FIM DO PROGRAMA                            *
; * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

	END
