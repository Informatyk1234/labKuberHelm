#!/bin/bash

# Budowanie obrazu Docker dla mikroserwisu wiadomości
docker build "$(dirname "$0")/message_service" -t messages:1.0 -f "$(dirname "$0")/Dockerfile"
# Ustawianie tagu dla serwisu 1 do wypuszczenia go do rejestru obrazów K3d
docker tag messages:1.0 localhost:5050/messages:1.0 
# Wypuszczenie obrazu serwisu 1 do rejestru obrazów K3d
docker push localhost:5050/messages:1.0

# Budowanie obrazu Docker dla mikroserwisu monitorującego mikroserwis wiadomości
docker build "$(dirname "$0")/user_service" -t users:1.1 -f "$(dirname "$0")/Dockerfile"
# Ustawianie tagu dla serwisu 2 do wypuszczenia go do rejestru obrazów K3d
docker tag users:1.1 localhost:5050/users:1.1
# Wypuszczenie obrazu serwisu 2 do rejestru obrazów K3d
docker push localhost:5050/users:1.1
