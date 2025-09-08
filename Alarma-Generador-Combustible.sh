#!/bin/bash

# Variables
INFLUX_URL="http://localhost:8086"
INFLUX_DB="Nombre_BD"
MEASUREMENT="GENERADOR-COMBUSTIBLE"

# Lista de números separados por espacios
numeros=("504XXXXXXXX" "504XXXXXXXX" "504XXXXXXXX" "504XXXXXXXX" "504XXXXXXXX")  # reemplaza con 
tus números

# Consulta para obtener el valor más reciente
QUERY='SELECT last(valor) FROM "'"$MEASUREMENT"'"'

# Ejecutar la consulta y obtener el valor
resultado=$(curl -s -G "$INFLUX_URL/query?db=$INFLUX_DB" --data-urlencode "q=$QUERY")
valor=$(echo "$resultado" | jq -r '.results[].series[].values[0][1]')

echo "El valor más reciente de $MEASUREMENT es: $valor"

# Si el valor es menor a 50, enviar a todos los números
if (( $(echo "$valor < 50" | bc -l) )); then
  echo "El valor es menor a 50, enviando notificaciones a varios números..."
  
  mensaje="🪫 NIVEL DE COMBUSTIBLE ES $valor %"
  
  for numero in "${numeros[@]}"
  do
    curl -X POST "https://www.waboxapp.com/api/send/chat" \
      --data-urlencode "token=API-TOKEN" \
      --data-urlencode "uid=SENDER" \
      --data-urlencode "to=$numero" \
      --data-urlencode "text=$mensaje"
    echo "Mensaje enviado a $numero"
  done
fi
