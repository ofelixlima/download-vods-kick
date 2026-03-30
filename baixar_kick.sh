#!/bin/bash

# --- INTERAÇÃO COM O USUÁRIO ---
echo "====================================================="
echo "      KICK VOD DOWNLOADER - MODO INTERATIVO"
echo "====================================================="

# Pedir a URL Base
echo "1. Cole a URL Base (ex: https://.../hls/1080p60/)"
echo "   Lembre-se de remover o '0.ts' ou '6.ts' do final!"
read -p "URL: " URL_BASE

# Pedir o nome do arquivo final
read -p "2. Qual será o nome do arquivo final? (ex: live_do_chief): " NOME_ARQUIVO
NOME_FINAL="${NOME_ARQUIVO}.mp4"

# Configurações internas
INICIO=0
FIM=1000000 

# --- EXECUÇÃO ---
# Criar pasta temporária limpa
mkdir -p pedacos_ts
rm -f pedacos_ts/*.ts pedacos_ts/lista.txt
cd pedacos_ts

echo "-----------------------------------------------------"
echo "Iniciando download dos segmentos em alta qualidade..."
echo "Pressione [CTRL+C] para interromper e processar o que já foi baixado."

for ((i=$INICIO; i<=$FIM; i++))
do
    echo -n "Baixando segmento $i... "
    
    # -f (erro se 404), -s (silent), -L (follow redirect)
    curl -f -s -L "${URL_BASE}${i}.ts" -o "$i.ts"
    
    if [ $? -eq 0 ]; then
        echo "OK"
    else
        echo -e "\n-----------------------------------------------------"
        echo "FIM DA LIVE OU ERRO NO SEGMENTO $i"
        break 
    fi
done

echo "Costurando arquivos com FFmpeg... Isso será rápido!"

# Ordenação natural para o Ubuntu não bagunçar a cronologia do vídeo
ls -1 *.ts | sort -V | sed "s/^/file '/;s/$/'/" > lista.txt

# Une tudo sem re-encodar (mantém a qualidade original 1080p ou 720p)
ffmpeg -f concat -safe 0 -i lista.txt -c copy "../$NOME_FINAL"

echo "====================================================="
echo "CONCLUÍDO! O vídeo está na pasta anterior como: $NOME_FINAL"
echo "====================================================="

# Volta para a pasta original
cd ..
