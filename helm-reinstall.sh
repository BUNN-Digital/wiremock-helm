#!/bin/bash
set -Eeuo pipefail

echo 'Your current k8s context:' "$(kubectl config get-contexts | grep '*' | grep -o -E -e 'BUN-CentralUS-[a-zA-Z]+-AKS[0-9]+' | uniq)"

read -p "Do you want to continue? (y/N) " -n 1 -r
echo    # new line
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
    exit 1
fi

set -x 

namespace="quality"
deployableName="wiremock"
directory="charts/wiremock/"

helm uninstall -n $namespace $deployableName || true
helm install -n $namespace --create-namespace $deployableName $directory -f $1
