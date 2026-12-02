#!/usr/bin/bash

if ! k3d registry get | grep labsk8s-registry &>/dev/null; then
    echo "Registry is not created. Will create it".
    k3d registry create labsk8s-registry --port 5050
fi

if ! k3d cluster get | grep labsk8s &>/dev/null; then
    echo "Cluster is not created. Will create it".
    k3d cluster create labsk8s \
        -p 8080:80@loadbalancer \
        -p 8443:443@loadbalancer \
        --registry-use k3d-labsk8s-registry:5050 \
        --registry-config ./registry-config.yaml
fi

if ! kubectl get po -n ingress-nginx | grep ingress-nginx &>/dev/null; then
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
fi

./microservices_task/build-images.sh
./postgres_task/build-images.sh
