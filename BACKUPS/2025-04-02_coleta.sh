#!/bin/bash

source /home/celeo/CELEO/Coleta_TELEASST/paths.sh
source /home/celeo/CELEO/Coleta_TELEASST/config.sh

coleta_nome_arquivos(){
	ARQUIVOS_2021=($(find ${BHARQS_2021} -regextype posix-extended -regex ${BH_REGEX_2021}))
}

coleta_dados_buffer(){
	IFS=$'\n'
	BUFFER=($(grep ',50,[01],[01]' ${1} | awk -F',' '{print $1","$2","$4}'))
}

formata_dados_buffer(){
	for LINHA in "${BUFFER[@]}"; do
		BUFFER1+=($(echo $LINHA |\
			   sed 's/,50,/,SJPCSJ,/g' |\
			   sed 's/,0$/,Ligacao inoperante/g' |\
			   sed 's/,1$/,Ligacao operacional/g'))
	done
	BUFFER=("${BUFFER1[@]}")
	unset BUFFER1
}

cria_indice_buffer(){
	BUFFER=($(printf '%s\n' "${BUFFER[*]}" |\
		  awk -F' ' '{ print $1" "$2" "$3 }'))
}

trata_dados_buffer(){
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
}
