#!/usr/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "To run this script you have to be root"
    exit 1
fi

arch=$(dpkg --print-architecture)
echo "Running environment installing script. Your architecture is ${arch}."

if ! command -v docker &>/dev/null; then
    echo "Docker daemon and client is not installed. Will install it"

    # Add Docker's official GPG key:
    apt-get update
    apt-get install ca-certificates curl gnupg
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg

    # Add the repository to Apt sources:
    echo \
        "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
    "$(. /etc/os-release && echo "$VERSION_CODENAME")" stable" |
        tee /etc/apt/sources.list.d/docker.list >/dev/null
    apt-get update

    # Installing docker daemon with client
    apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin

    # Adding permissions to use docker socket
    chmod 666 /var/run/docker.sock

    if ! command -v docker &>/dev/null; then
        echo "could not install docker"
        exit 1
    fi
    echo "Docker was installed"
fi

if ! command -v kubectl &>/dev/null; then
    echo "Kubectl is not installed. Will install it."

    curl -LO https://dl.k8s.io/release/v1.28.3/bin/linux/${arch}/kubectl
    install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
    rm -f ./kubectl

    if ! command -v kubectl &>/dev/null; then
        echo "could not install kubectl"
        exit 1
    fi
    echo "Kubectl was installed"
fi

if ! command -v k3d &>/dev/null; then
    echo "K3d Kubernetes local cluster is not installed. Will install it."
    curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

    if ! command -v k3d &>/dev/null; then
        echo "could not install k3d"
        exit 1
    fi
    echo "K3d was installed"
fi

if ! command -v helm &>/dev/null; then
    echo "Helm is not installed. Will install it."

    curl -LO https://get.helm.sh/helm-v3.13.1-linux-${arch}.tar.gz
    tar -zxvf helm-v3.13.1-linux-${arch}.tar.gz
    mv linux-${arch}/helm /usr/local/bin/helm
    rm -rf helm-v3.13.1-linux-${arch}.tar.gz linux-${arch}

    if ! command -v helm &>/dev/null; then
        echo "could not install helm"
        exit 1
    fi
    echo "Helm was installed"
fi

if ! command -v jq &>/dev/null; then
    echo "JQ is not installed. Will install it."
    apt install jq
fi
