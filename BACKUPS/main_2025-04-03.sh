#!/bin/bash

source /home/celeo/CELEO/Coleta_TELEASST/coleta.sh

coleta_nome_arquivos

for bhlia_arq in "${ARQUIVOS_2021[@]}"; do
	printf "${bhlia_arq##*/}"
	coleta_dados ${bhlia_arq}
	formata_dados
	cria_indice
	trata_dados
	printf " - OK\n"
done

