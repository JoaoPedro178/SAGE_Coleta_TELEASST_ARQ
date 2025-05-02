#!/bin/bash

source /home/celeo/CELEO/Coleta_TELEASST/paths.sh
#source /home/celeo/CELEO/Coleta_TELEASST/config.sh

limpa_buffer(){
	echo "" > ${BUFFER}
	echo "" > ${BUFFER_1}
	echo "" > ${BUFFER_2}
	echo "" > ${ARQUIVOS_2021}
}

coleta_nome_arquivos(){
	find ${BHARQS_2021} -regextype posix-extended -regex '^.*bhlia_h_2021_01_[0-9]{2}\.dados$' > ${ARQUIVOS_2021}
}

coleta_dados_buffer(){
	DADOS=$(grep -h ",50,[01],[01]" ${BHARQS_2021}/bhlia_h*dados)
	#for linha in $(awk -F'dados:' '{print $1}' <<<$DADOS | sed 's/ /_/g'); do
	for linha in $(sed 's/ /_/g' <<<$DADOS); do
		grep ",50," <<<${linha} > ${BUFFER_1}
		grep ',[01],[01]$' ${BUFFER_1} >> ${BUFFER_2}
	done
	cat ${BUFFER_2} > ${BUFFER}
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
	sed -i '1d' ${BUFFER}
	sed -i 's/\s/_/' ${BUFFER}
	for linha in $(cat $BUFFER); do
		ESTADO=$(echo $linha | awk -F',' '{print $NF}')
		if [[ ! ${ESTADO_ANTERIOR} ]]; then
			ESTADO_ANTERIOR=$(echo $linha | awk -F',' '{print $NF}')
			echo "$linha" > ${BUFFER_1}
		fi
		if [ "$ESTADO" != "$ESTADO_ANTERIOR" ]; then
			echo "$linha" >> ${BUFFER_1}
			ESTADO_ANTERIOR=$(echo $linha | awk -F',' '{print $NF}')
		fi
	done
	cat ${BUFFER_1} > ${BUFFER}
	unset ESTADO_ANTERIOR
}

gera_resultado(){
	cat ${BUFFER} | cut -d, -f2-4 > ${BUFFER_1}
	sed 's/_/ /g' <<<$(cat $BUFFER_1) >> ${RESULT_DADOS_2021}
}

limpa_buffer
coleta_nome_arquivos

#for bhlia_arq in $(cat $ARQUIVOS_2021); do
#	echo $bhlia_arq
	coleta_dados_buffer #$bhlia_arq
	formata_dados_buffer
	cria_indice_buffer
	trata_dados_buffer
	gera_resultado
#done




