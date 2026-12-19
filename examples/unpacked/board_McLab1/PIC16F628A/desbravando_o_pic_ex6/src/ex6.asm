;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                     CONTADOR FINAL - EX6                        *
;*                       DESBRAVANDO O PIC                         *
;*       DESENVOLVIDO PELA MOSAICO ENGENHARIA E CONSULTORIA        *
;*      VERSÃO: 1.0                             DATA: 30/10/01     *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                      DESCRIÇÃO DO ARQUIVO                       *
;*-----------------------------------------------------------------*
;*  CONTADOR QUE UTILIZA DOIS BOTÕES PARA INCREMENTAR E DECRE-     *
;*  MENTAR O VALOR CONTROLADO PELA VARIÁVEL "CONTADOR". ESTA       *
;*  VARIÁVEL ESTÁ LIMITADA PELAS CONSTANTES "MIN" E "MAX".         *
;*  O VALOR DO CONTADOR É MOSTRADO NO DISPLAY E ARMAZENADO NA      *
;*  EEPROM PARA NÃO SER PERDIDO MESMO NO CASO DE RESET.            *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                     ARQUIVOS DE DEFINIÇÕES                      *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

#include <xc.inc>
#include <pic16f628a.inc>
	config FOSC = XT, WDTE = OFF, PWRTE = ON, MCLRE = ON, BOREN = ON, LVP = OFF, CPD = OFF, CP = OFF

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                    PAGINAÇÃO DE MEMÓRIA                         *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;DEFINIÇÃO DE COMANDOS DE USUÁRIO PARA ALTERAÇÃO DA PÁGINA DE MEMÓRIA

#define BANK0 BCF STATUS,5
#define BANK1 BSF STATUS,5

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                         VARIÁVEIS                               *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; DEFINIÇÃO DOS NOMES E ENDEREÇOS DE TODAS AS VARIÁVEIS UTILIZADAS 
; PELO SISTEMA

				;USUÁRIO

W_TEMP EQU 0x20 ;REGISTRADORES TEMPORÁRIOS PARA
STATUS_TEMP EQU 0x21 ;INTERRUPÇÕES
				;ESTAS VARIÁVEIS NEM SERÃO UTI-
				;LIZADAS
CONTADOR EQU 0x22 ;ARMAZENA O VALOR DA CONTAGEM
FLAGS EQU 0x23 ;ARMAZENA OS FLAGS DE CONTROLE
FILTRO1 EQU 0x24 ;FILTRAGEM PARA O BOTÃO 1
FILTRO2 EQU 0x25 ;FILTRAGEM PARA O BOTÃO 2


;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                        FLAGS INTERNOS                           *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; DEFINIÇÃO DE TODOS OS FLAGS UTILIZADOS PELO SISTEMA

#define ST_BT1 FLAGS,0
#define ST_BT2 FLAGS,1

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                         CONSTANTES                              *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; DEFINIÇÃO DE TODAS AS CONSTANTES UTILIZADAS PELO SISTEMA

MIN EQU 0 ;VALOR MINIMO PARA O CONTADOR
MAX EQU 15 ;VALOR MÁXIMO PARA O CONTADOR
T_FILTRO EQU 255 ;FILTRO PARA BOTÃO
POS_MEM EQU 0 ;ENDEREÇO DA EEPROM ONDE SERÁ
				;ARMAZENADO O VALOR DO CONTADOR
	
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                           ENTRADAS                              *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; DEFINIÇÃO DE TODOS OS PINOS QUE SERÃO UTILIZADOS COMO ENTRADA
; RECOMENDAMOS TAMBÉM COMENTAR O SIGNIFICADO DE SEUS ESTADOS (0 E 1)

#define BOTAO1 PORTA,1
			; 0 -> PRESSIONADO
			; 1 -> LIBERADO

#define BOTAO2 PORTA,2
			; 0 -> PRESSIONADO
			; 1 -> LIBERADO

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                           SAÍDAS                                *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; DEFINIÇÃO DE TODOS OS PINOS QUE SERÃO UTILIZADOS COMO SAÍDA
; RECOMENDAMOS TAMBÉM COMENTAR O SIGNIFICADO DE SEUS ESTADOS (0 E 1)


;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                    INICIALIZAÇÃO DA EEPROM                      *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

	PSECT edata
	DS POS_MEM
	DW	5 ;VALOR INICIAL PARA CONTADOR = 5
				;VIDE DIRETRIZ "DE" NO APÊNDICE B

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                       VETOR DE RESET                            *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

	PSECT code,abs
	ORG	0x00 ;ENDEREÇO INICIAL DE PROCESSAMENTO
	GOTO	INICIO
	
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                    INÍCIO DA INTERRUPÇÃO                        *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; AS INTERRUPÇÕES NÃO SERÃO UTILIZADAS, POR ISSO PODEMOS SUBSTITUIR
; TODO O SISTEMA EXISTENTE NO ARQUIVO MODELO PELO APRESENTADO ABAIXO
; ESTE SISTEMA NÃO É OBRIGATÓRIO, MAS PODE EVITAR PROBLEMAS FUTUROS

	ORG	0x04 ;ENDEREÇO INICIAL DA INTERRUPÇÃO
	RETFIE			 ;RETORNA DA INTERRUPÇÃO

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                 ROTINA DE CONVERSÃO BINÁRIO -> DISPLAY          *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; ESTA ROTINA IRÁ RETORNAR EM W, O SIMBOLO CORRETO QUE DEVE SER
; MOSTRADO NO DISPLAY PARA CADA VALOR DE CONTADOR. O RETORNO JÁ ESTÁ
; FORMATADO PARA AS CONDIÇÕES DE LIGAÇÃO DO DISPLAY AO PORTB.
;	   a
;     **********
;     *        *
;   f *        * b
;     *    g   *
;     **********
;     *        *
;   e *        * c
;     *    d   *
;     **********  *.

CONVERTE:
	MOVF	CONTADOR,W	 ;COLOCA CONTADOR EM W
	ANDLW	0b00001111	 ;MASCARA VALOR DE CONTADOR
				;CONSIDERAR SOMENTE ATÉ 15
	ADDWF	PCL,F

;		B'EDC.BAFG'	; POSIÇÃO CORRETA DOS SEGUIMENTOS
	RETLW	0b11101110	 ; 00 - RETORNA SÍMBOLO CORRETO 0
	RETLW	0b00101000	 ; 01 - RETORNA SÍMBOLO CORRETO 1
	RETLW	0b11001101	 ; 02 - RETORNA SÍMBOLO CORRETO 2
	RETLW	0b01101101	 ; 03 - RETORNA SÍMBOLO CORRETO 3
	RETLW	0b00101011	 ; 04 - RETORNA SÍMBOLO CORRETO 4	
	RETLW	0b01100111	 ; 05 - RETORNA SÍMBOLO CORRETO 5	
	RETLW	0b11100111	 ; 06 - RETORNA SÍMBOLO CORRETO 6	
	RETLW	0b00101100	 ; 07 - RETORNA SÍMBOLO CORRETO 7	
	RETLW	0b11101111	 ; 08 - RETORNA SÍMBOLO CORRETO 8	
	RETLW	0b01101111	 ; 09 - RETORNA SÍMBOLO CORRETO 9	
	RETLW	0b10101111	 ; 10 - RETORNA SÍMBOLO CORRETO A	
	RETLW	0b11100011	 ; 11 - RETORNA SÍMBOLO CORRETO b	
	RETLW	0b11000110	 ; 12 - RETORNA SÍMBOLO CORRETO C	
	RETLW	0b11101001	 ; 13 - RETORNA SÍMBOLO CORRETO d	
	RETLW	0b11000111	 ; 14 - RETORNA SÍMBOLO CORRETO E	
	RETLW	0b10000111	 ; 15 - RETORNA SÍMBOLO CORRETO F	

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                  ROTINA DE LEITURA NA E2PROM                  *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; ESTA ROTINA LÊ O BYTE DO ENDEREÇO ACERTADO POR EEADR E COLOCA
; O VALOR EM W.

LE_E2PROM:

	BANK1			 ;BANCO 1
	BSF	EECON1,0 ;PREPARA LEITURA
	MOVF	EEDATA,W	 ;COLOCA DADO EM W
	BANK0
	RETURN			 ;RETORNA

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                  ROTINA DE ESCRITA NA E2PROM                  *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; ESTA ROTINA ESCREVE O DADO PASSSADO EM W NO ENDEREÇO ACERTADO
; ANTERIORMENTE EM EEADR

ESCR_E2PROM:
	BANK1			 ;BANCO 1
	MOVWF	EEDATA		 ;ACERTA DADO PASSADO EM W 
	BCF	INTCON,7 ;DESABILITA INTERRUPÇÕES
	BSF	EECON1,2 ;HABILITA ESCRITA
	MOVLW	0x55		 ;INICIALIZAÇÃO DA ESCRITA
	MOVWF	EECON2
	MOVLW	0xAA
	MOVWF	EECON2
	BSF	EECON1,1 ;INICIA ESCRITA
	BCF	EECON1,2
	BTFSC	EECON1,1 ;ACABOU ESCRITA?
	GOTO	$-1		 ;NÃO, AGUARDA
	BANK0			 ;SIM, BANCO 0
	BSF	INTCON,7 ;HABILITA INTERRUPÇÕES
	RETURN			 ;RETORNA

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*             ROTINA DE LEITURA DO VALOR DO CONTADOR              *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; ESTA ROTINA LÊ O VALOR DA MEMÓRIA E COLOCA O RESULTADO NA
; VARIÁVEL "CONTADOR".

LE_CONTA:

	MOVLW	POS_MEM
	BANK1
	MOVWF	EEADR		 ;ACERTA O ENDEREÇO PARA LEITURA
	CALL	LE_E2PROM	 ;EFETUA A LEITURA DA EEPROM
	MOVWF	CONTADOR	 ;ATUALIZA O CONTADOR
	RETURN			 ;RETORNA

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*             ROTINA DE ESCRITA DO VALOR DO CONTADOR              *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
; ESTA ROTINA ESCREVE O VALOR ATUAL DE CONTADOR NA MEMÓRIA EEPROM

ESCR_CONTA:

	MOVLW	POS_MEM
	BANK1
	MOVWF	EEADR		 ;ACERTA O ENDEREÇO PARA LEITURA
	BANK0
	MOVF	CONTADOR,W	 ;COLOCA CONTADOR EM W
	CALL	ESCR_E2PROM	 ;EFETUA A ESCRITA EEPROM
	RETURN			 ;RETORNA

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                     INICIO DO PROGRAMA                          *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
	
INICIO:
	BANK1			 ;ALTERA PARA O BANCO 1
	MOVLW	0b00000110
	MOVWF	TRISA		 ;DEFINE RA1 E 2 COMO ENTRADA E DEMAIS
				;COMO SAÍDAS
	MOVLW	0b00000000
	MOVWF	TRISB		 ;DEFINE TODO O PORTB COMO SAÍDA
	MOVLW	0b10000000
	MOVWF	OPTION_REG	 ;PRESCALER 1:2 NO TMR0
				;PULL-UPS DESABILITADOS
				;AS DEMAIS CONFG. SÃO IRRELEVANTES
	MOVLW	0b00000000
	MOVWF	INTCON		 ;TODAS AS INTERRUPÇÕES DESLIGADAS
	BANK0			 ;RETORNA PARA O BANCO 0
	MOVLW	0b00000111
	MOVWF	CMCON		 ;DEFINE O MODO DE OPERAÇÃO DO COMPARADOR ANALÓGICO

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                     INICIALIZAÇÃO DAS VARIÁVEIS                 *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

	CLRF	PORTA		 ;LIMPA O PORTA
	CLRF	PORTB		 ;LIMPA O PORTB
	CLRF	FLAGS		 ;LIMPA TODOS OS FLAGS
	CALL	LE_CONTA	 ;INICIALIZA CONTADOR COM VALOR
				;DA EEPROM
	GOTO	ATUALIZA	 ;ATUALIZA O DISPLAY INICIALMENTE

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                     ROTINA PRINCIPAL                            *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
MAIN:
	MOVLW	T_FILTRO

	MOVWF	FILTRO1		 ;INICIALIZA FILTRO1 = T_FILTRO
	MOVWF	FILTRO2		 ;INICIALIZA FILTRO2 = T_FILTRO

CHECA_BT1:

	BTFSC	BOTAO1		 ;O BOTÃO 1 ESTÁ PRESSIONADO?
	GOTO	BT1_LIB		 ;NÃO, ENTÃO TRATA COMO LIBERADO
				;SIM

	DECFSZ	FILTRO1,F	 ;DECREMENTA O FILTRO DO BOTÃO
				;TERMINOU?
	GOTO	CHECA_BT1	 ;NÃO, CONTINUA ESPERANDO
				;SIM

	BTFSS	ST_BT1		 ;BOTÃO JÁ ESTAVA PRESSIONADO?
	GOTO	DEC_L		 ;NÃO, EXECUTA AÇÃO DO BOTÃO
	GOTO	CHECA_BT2	 ;SIM, CHECA BOTÃO 2

BT1_LIB:
	BCF	ST_BT1		 ;MARCA BOTÃO 1 COMO LIBERADO

CHECA_BT2:

	BTFSC	BOTAO2		 ;O BOTÃO 2 ESTÁ PRESSIONADO?
	GOTO	BT2_LIB		 ;NÃO, ENTÃO TRATA COMO LIBERADO
				;SIM
	DECFSZ	FILTRO2,F	 ;DECREMENTA O FILTRO DO BOTÃO
				;TERMINOU?
	GOTO	CHECA_BT2	 ;NÃO, CONTINUA ESPERANDO
				;SIM
	BTFSS	ST_BT2		 ;BOTÃO JÁ ESTAVA PRESSIONADO?
	GOTO	INC_L		 ;NÃO, EXECUTA AÇÃO DO BOTÃO
	GOTO	MAIN		 ;SIM, VOLTA AO LOOPING

BT2_LIB:
	BCF	ST_BT2		 ;MARCA BOTÃO 2 COMO LIBERADO
	GOTO	MAIN		 ;RETORNA AO LOOPING

DEC_L: ;AÇÃO DE DECREMENTAR
	BSF	ST_BT1		 ;MARCA BOTÃO 1 COMO JÁ PRESSIONADO
	MOVF	CONTADOR,W	 ;COLOCA CONTADOR EM W
	XORLW	MIN		 ;APLICA XOR ENTRE CONTADOR E MIN
				;PARA TESTAR IGUALDADE. SE FOREM
				;IGUAIS, O RESULTADO SERÁ ZERO
	BTFSC	STATUS,2 ;RESULTOU EM ZERO?
	GOTO	MAIN		 ;SIM, RETORNA SEM AFETAR CONT.
				;NÃO
	DECF	CONTADOR,F	 ;DECREMENTA O CONTADOR
	CALL	ESCR_CONTA	 ;ATUALIZA O VALOR DE CONTADOR NA 
				;EEPROM
	GOTO	ATUALIZA	 ;ATUALIZA O DISPLAY

INC_L: ;AÇÃO DE INCREMENTAR
	BSF	ST_BT2		 ;MARCA BOTÃO 2 COMO JÁ PRESSIONADO
	MOVF	CONTADOR,W	 ;COLOCA CONTADOR EM W
	XORLW	MAX		 ;APLICA XOR ENTRE CONTADOR E MAX
				;PARA TESTAR IGUALDADE. SE FOREM
				;IGUAIS, O RESULTADO SERÁ ZERO
	BTFSC	STATUS,2 ;RESULTOU EM ZERO?
	GOTO	MAIN		 ;SIM, RETORNA SEM AFETAR CONT.
				;NÃO
	INCF	CONTADOR,F	 ;INCREMENTA O CONTADOR
	CALL	ESCR_CONTA	 ;ATUALIZA O VALOR DE CONTADOR NA 
				;EEPROM

ATUALIZA: ;ATUALIZAÇÃO DO DISPLAY
	CALL	CONVERTE	 ;CONVERTE CONTADOR NO NÚMERO DO
				;DISPLAY
	MOVWF	PORTB		 ;ATUALIZA O PORTB PARA
				;VISUALIZARMOS O VALOR DE CONTADOR
				;NO DISPLAY
	GOTO	MAIN		 ;NÃO, VOLTA AO LOOP PRINCIPAL

;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
;*                       FIM DO PROGRAMA                           *
;* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *

	END
