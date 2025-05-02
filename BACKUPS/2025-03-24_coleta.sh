#!/bin/bash

source /home/celeo/CELEO/Coleta_TELEASST/paths.sh

limpa_buffer(){
	printf "" > ${BUFFER}
	printf "" > ${BUFFER_1}
	printf "" > ${BUFFER_2}
	printf "" > ${ARQUIVOS_2021}
}

coleta_nome_arquivos(){
	find ${BHARQS_2021} -regextype posix-extended -regex '^.*bhlia_h_2021_[0-9]{2}_[0-9]{2}\.dados$' > ${ARQUIVOS_2021}
}

coleta_dados_buffer(){
	for linha in $(sed 's/ /_/g' <<<$(cat $1)); do
		grep ",50," <<<${linha} > ${BUFFER_1}
		grep ',[01],[01]$' ${BUFFER_1} >> ${BUFFER_2}
	done
	cat ${BUFFER_2} > ${BUFFER}
	printf "" > ${BUFFER_2}
}

formata_dados_buffer(){
	sed 's/,50,/,SJPCSJ,/g' <<<$(cat $BUFFER) > ${BUFFER_1}
	sed 's/,0$/,Ligacao inoperante/g' <<<$(cat $BUFFER_1) > ${BUFFER}
	sed 's/,1$/,Ligacao operacional/g' <<<$(cat $BUFFER) > ${BUFFER_1}
	awk -F',' '{print $1","$2","$4}' <<<$(cat $BUFFER_1) > ${BUFFER}
}

cria_indice_buffer(){
	nl -s',' <<<$(cat $BUFFER) | awk -F' ' '{ print $1" "$2 }' > ${BUFFER_1}
	cat ${BUFFER_1} > ${BUFFER}
}

trata_dados_buffer(){
	sed -i 's/\s/_/' ${BUFFER}
	for linha in $(cat $BUFFER); do
		ESTADO=$(echo $linha | awk -F',' '{print $NF}')
		if [[ ! ${ESTADO_ANTERIOR} ]]; then
			ESTADO_ANTERIOR=$(awk -F',' '{print $NF}' <<<${linha})
			echo "$linha" > ${BUFFER_1}
		fi
		if [ "$ESTADO" != "$ESTADO_ANTERIOR" ]; then
			echo "$linha" >> ${BUFFER_1}
			ESTADO_ANTERIOR=$(awk -F',' '{print $NF}' <<<${linha})
		fi
	done
	cat ${BUFFER_1} > ${BUFFER}
	unset ESTADO_ANTERIOR
}

gera_resultado(){
	cat ${BUFFER} | cut -d, -f2-4 > ${BUFFER_1}
	grep -vE "[0-9]{2}:00:00[+-]0[03]" ${BUFFER_1} > ${BUFFER}
	sed 's/_/ /g' <<<$(cat $BUFFER) >> ${RESULT_DADOS_2021}
}
