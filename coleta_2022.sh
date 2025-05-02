#!/bin/bash

#### DIRETORIOS
APLICACAO="/home/celeo/CELEO/Coleta_TELEASST"
RESULT="${APLICACAO}/RESULT"

#### 2022
BHARQS_2022="/buffer-bh/bharqs/backup/BHARQS_2022"
RESULT_DADOS_2022="${RESULT}/dados_2022.csv"
BH_REGEX_2022=$(printf '^.*bhpds_h_2022-[0-9]{2}-[0-9]{2}\.dados$')
ARQUIVOS_2022=($(find ${BHARQS_2022} -regextype posix-extended -regex ${BH_REGEX_2022}))

for bhlia_arq in "${ARQUIVOS_2022[@]}"; do

	printf "${bhlia_arq##*/}"	

	#### COLETA DADOS
	IFS=$'\n'
	BUFFER=($(grep ',56779,[0-3],' ${bhlia_arq} | awk -F',' '{print $1","$3","$5}'))
	
	for LINHA in "${BUFFER[@]}"; do
		ESTADO=$(echo $LINHA | cut -d, -f3)
		ESTADO_0B=$(python -c "print('{:032b}'.format($ESTADO))")
		BUFFER1+=($(echo $LINHA | awk -F, -v estad=$ESTADO_0B  '{ print $1","$2","estad }'))
	done

	BUFFER=("${BUFFER1[@]}")

	unset BUFFER1
	
	#### FORMATA DADOS
	for LINHA in "${BUFFER[@]}"; do
		BUFFER1+=($(echo $LINHA |\
			   sed 's/,56779,/,SJPCSJ,/g' |\
			   sed 's/0$/,Ligacao inoperante/g' |\
			   sed 's/1$/,Ligacao operacional/g' |\
			   awk -F',' '{ print $1","$2","$4 }'))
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
		echo "${BUFFER1[*]}" >> "${RESULT_DADOS_2022}"
	fi
	unset BUFFER1
	printf " - OK\n"
done
