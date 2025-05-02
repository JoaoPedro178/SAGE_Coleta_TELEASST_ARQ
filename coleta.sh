#!/bin/bash

#### DIRETORIOS
APLICACAO="/home/celeo/CELEO/Coleta_TELEASST"
RESULT="${APLICACAO}/RESULT"

#### 2021
BHARQS_2021="/buffer-bh/bharqs/backup/BHARQS_2021"
RESULT_DADOS_2021="${RESULT}/dados_2021.csv"
BH_REGEX_2021=$(printf '^.*bhlia_h_2021_[0-9]{2}_[0-9]{2}\.dados$')
ARQUIVOS_2021=($(find ${BHARQS_2021} -regextype posix-extended -regex ${BH_REGEX_2021}))

for bhlia_arq in "${ARQUIVOS_2021[@]}"; do

	printf "${bhlia_arq##*/}"	

	#### COLETA DADOS
	IFS=$'\n'
	BUFFER=($(grep ',50,[01],[01]' ${bhlia_arq} | awk -F',' '{print $1","$2","$4}'))

	#### FORMATA DADOS
	for LINHA in "${BUFFER[@]}"; do
		BUFFER1+=($(echo $LINHA |\
			   sed 's/,50,/,SJPCSJ,/g' |\
			   sed 's/,0$/,Ligacao inoperante/g' |\
			   sed 's/,1$/,Ligacao operacional/g'))
	done
	BUFFER=("${BUFFER1[@]}")
	unset BUFFER1

	#### CRIA ÍNDICE
	BUFFER=($(printf '%s\n' "${BUFFER[*]}" |\
		  awk -F' ' '{ print $1" "$2" "$3 }'))

	#### TRATA DADOS
	unset BUFFER1
	for LINHA in "${BUFFER[@]}"; do
		ESTADO=$(echo $LINHA | awk -F',' '{print $NF}')
		if [[ ! ${ESTADO_ANTERIOR} ]]; then
			ESTADO_ANTERIOR=$(echo ${LINHA} | awk -F',' '{print $NF}')
			BUFFER1=($(echo ${LINHA}))
		fi
		if [ "$ESTADO" != "$ESTADO_ANTERIOR" ]; then
			BUFFER1+=($(echo ${LINHA}))
			ESTADO_ANTERIOR=$(echo ${LINHA} | awk -F',' '{ print $NF }')
		fi
	done
	if [ ! -z "${BUFFER1[*]}" ]; then
		echo "${BUFFER1[*]}" >> "${RESULT}/dados_2021_12.csv"
	fi
	unset BUFFER1
	printf " - OK\n"
done
