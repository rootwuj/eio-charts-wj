#!/bin/bash
set -euo pipefail

cd $(dirname $0)

# CAS Initializr version: 6.5.6
CAS_VERSION="6.5.6"

# Ensure kubectl installed
type kubectl
# Ensure Java installed
# NOTE: CAS 6.5.6 requires JDK 11
java -version

function launch_cas_initializr_container() {
    echo "Launching CAS Initializr server..."
    if sudo docker run -d -p 38080:8080 --name cas-initializr -t apereo/cas-initializr:$CAS_VERSION ; then
        echo "Started CAS Initializr container"
    else
        echo "CAS Initializr server already started"
    fi

    # waiting for web server started
    i=1
    while ! curl -I http://127.0.0.1:38080/starter.tgz &> /dev/null && [[ $i -le 30 ]];
    do
        sleep 1;
        echo "Waiting for 'CAS Initializr' server ready: $i"
        curl -I http://127.0.0.1:38080/starter.tgz || echo -n ""
        i=$(( $i + 1 ))
    done
    if [[ $i -gt 30 ]]; then
        echo "ERROR: Waiting for CAS Initializr server timeout"
        # cleanup
        sudo docker kill cas-initializr || echo -n ""
        sudo docker rm cas-initializr
    fi
    echo "CAS Initializr server started"
}

function getcas() {
    url="http://127.0.0.1:38080/starter.tgz"
    # url="https://casinit.herokuapp.com/starter.tgz"
    projectType="cas-overlay"
    dependencies=""
    directory="overlay"
    for arg in $@; do
    case "$arg" in
    --url|-u)
        url=$2
        shift 1
        ;;
    --type|-t)
        projectType=$2
        shift 1
        ;;
    --directory|--dir|-d)
        directory=$2
        shift 1
        ;;
    --casVersion|--cas)
        casVersion="-d casVersion=$2"
        shift 1
        ;;
    --bootVersion|--springBootVersion|--boot)
        bootVersion="-d bootVersion=$2"
        shift 1
        ;;
    --modules|--dependencies|--extensions|-m)
        dependencies="-d dependencies=$2"
        shift 1
        ;;
    *)
        shift
        ;;
    esac
    done
    rm -Rf ./${directory}
    echo -e "Generating project ${projectType} with dependencies ${dependencies}..."
    cmd="curl ${url} -d type=${projectType} -d baseDir=${directory} ${dependencies:-} ${casVersion:-} ${bootVersion:-} | tar -xzvf -"
    echo -e "${cmd}"
    eval "${cmd}"
    ls
}

# Ensure KUBECONFIG environment variable or kube config file exists
if [[ -z "${KUBECONFIG:-}" && ! -e "${HOME}/.kube/config" ]]; then
    echo "KUBECONFIG environment variable or ${HOME}/.kube/config file should be configured!"
    echo "export KUBECONFIG=\"${HOME}/.kube/config\""
    exit 1
fi

# Launch CAS Initializr server
launch_cas_initializr_container

# Get CAS Initializr
if [[ -e "./overlay/helm" ]]; then
    rm -r ./overlay/helm
fi
getcas --modules duo,oidc,jsonsvc,ldap

# Ensure CAS Initializr exists
if [[ ! -e "./overlay/helm" ]]; then
    echo "ERROR: Folder './overlay/helm' does not exists!"
    exit 1
fi

## Build CAS docker image
# cd overlay/
# ./gradlew clean build jibBuildTar --refresh-dependencies
# Load image into docker
# docker load < build/jib-image.tar
# cd ..

cd overlay/helm
chmod +x ./*.sh
# create secret for tomcat
./create-cas-server-keystore-secret.sh
# create secret for ingress controller to use with CAS ingress
# (nginx-ingress will use default if not created)
./create-ingress-tls.sh
# create configmap containing SSL trust store
./create-truststore.sh

# cleanup
sudo docker kill cas-initializr || echo -n ""
sudo docker rm cas-initializr

echo "Done"
