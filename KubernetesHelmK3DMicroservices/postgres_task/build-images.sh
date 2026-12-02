#!/bin/bash

# Budowanie obrazu Docker dla migratora
docker build "$(dirname "$0")/migrator-src" -t migrator:1.0
# Ustawianie tagu dla migratora do wypuszczenia go do rejestru obrazów K3d
docker tag migrator:1.0 localhost:5050/migrator:1.0 
# Wypuszczenie obrazu migratora do rejestru obrazów K3d
docker push localhost:5050/migrator:1.0
