#!/bin/bash

source /home/celeo/CELEO/Coleta_TELEASST/paths.sh

limpa_buffer(){
	echo "" > $BUFFER
	echo "" > $BUFFER_1 
	echo "" > $BUFFER_2
}

coleta_dados_buffer(){
	DADOS=$(cat $DADOS_2021)
	for linha in $(awk -F'dados:' '{print $2}' <<<$DADOS | sed 's/ /_/g'); do
		grep ",50," <<<$linha > $BUFFER_1
		grep ',1,[01]$' $BUFFER_1 >> $BUFFER_2
	done
	cat $BUFFER_2 > $BUFFER
}

formata_dados_buffer(){
	sed 's/,50,/,SJPCSJ,/g' <<<$(cat $BUFFER_2) > $BUFFER_1
	sed 's/,0$/,Ligacao inoperante/g' <<<$(cat $BUFFER_1) > $BUFFER_2
	sed 's/,1$/,Ligacao operacional/g' <<<$(cat $BUFFER_2) > $BUFFER_1
	awk -F',' '{print $1","$2","$4}' <<<$(cat $BUFFER_1) > $BUFFER_2
	cat $BUFFER_2 > $BUFFER
}

cria_indice_buffer(){
	nl -s',' <<<$(cat $BUFFER_2) | awk -F' ' '{ print $1" "$2 }' > $BUFFER
}

limpa_buffer
coleta_dados_buffer
formata_dados_buffer
cria_indice_buffer

cat $BUFFER

