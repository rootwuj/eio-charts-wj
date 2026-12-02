#!/bin/bash

set -e -x

echo "######## Starting shibboleth-idp server ########"

IDP_HOME="/opt/shibboleth-idp"
CATALINA_BASE="/apache-tomcat-8.5.87"
WORKDIR="/shibboleth-resource"
SHIBBOLETH_INSTALLED_FILE="/shibboleth-installed"

cd ${WORKDIR}

# Install shibboleth if first initialized
if [[ ! -f "${SHIBBOLETH_INSTALLED_FILE}" ]]; then
    echo "####### Install shibboleth-idp server ########"
    # Extract tgz files
    tar -zxf apache-tomcat-8.5.87.tar.gz -C /
    tar -zxf shibboleth-identity-provider-3.4.8.tar.gz -C /
    # Add symbol link
    ln -s /apache-tomcat-8.5.87 /apache-tomcat
    ln -s /shibboleth-identity-provider-3.4.8 /shibboleth

    # Install shibboleth
    expect ./install.exp
    # ldap.properties
    cp ldap.properties ${IDP_HOME}/conf/
    # attribute-resolver
    mv ${IDP_HOME}/conf/attribute-resolver.xml \
        ${IDP_HOME}/conf/attribute-resolver-default.xml
    cp attribute-resolver.xml ${IDP_HOME}/conf/
    # attribute-filter
    cp attribute-filter.xml ${IDP_HOME}/conf/
    # access-control
    cp access-control.xml ${IDP_HOME}/conf/
    # web.xml
    cp web.xml /${IDP_HOME}/edit-webapp/WEB-INF/
    cd ${IDP_HOME}/edit-webapp/WEB-INF/lib
    cp ${WORKDIR}/jstl-1.2.jar ./
    chmod +x ./jstl-1.2.jar
    /${IDP_HOME}/bin/build.sh
    # trustany-ssl
    cd ${CATALINA_BASE}/lib
    cp ${WORKDIR}/trustany-ssl-1.0.0.jar ./
    # server.xml
    cd ${WORKDIR}
    cp server.xml ${CATALINA_BASE}/conf/
    # idp.xml
    mkdir -p ${CATALINA_BASE}/conf/Catalina/localhost/
    cp idp.xml ${CATALINA_BASE}/conf/Catalina/localhost/
    # rancher-metadata.xml
    if [[ -e "rancher-metadata.xml" ]]; then
        cp rancher-metadata.xml /${IDP_HOME}/metadata/
        cp metadata-providers.xml /${IDP_HOME}/conf/
    else
        echo "#################################################"
        echo "# WARNING: rancher-metadata.xml not configured! #"
        echo "#################################################"
    fi
    # Done
    echo 1 > ${SHIBBOLETH_INSTALLED_FILE}
    echo "####### Finished to install shibboleth-idp ########"
fi

${CATALINA_BASE}/bin/startup.sh

sleep infinity
