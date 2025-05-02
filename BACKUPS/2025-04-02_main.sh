#!/bin/bash

source /home/celeo/CELEO/Coleta_TELEASST/coleta.sh

coleta_nome_arquivos

for bhlia_arq in "${ARQUIVOS_2021[@]}"; do
	printf "${bhlia_arq##*/}"
	coleta_dados_buffer ${bhlia_arq}
	formata_dados_buffer
	cria_indice_buffer
	trata_dados_buffer
	printf " - OK\n"
done

