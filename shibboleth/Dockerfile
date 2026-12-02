FROM ubuntu:20.04

ENV IDP_HOME /opt/shibboleth-idp
ENV CATALINA_BASE /apache-tomcat-8.5.83

# Install dependencies
RUN apt -y update
RUN apt -y install wget curl vim less unzip tar gzip expect iproute2 openjdk-8-jdk

RUN mkdir /shibboleth-resource
WORKDIR /shibboleth-resource

# Download shibboleth and tomcat
RUN wget https://mirrors.bfsu.edu.cn/apache/tomcat/tomcat-8/v8.5.87/bin/apache-tomcat-8.5.87.tar.gz
RUN wget https://shibboleth.net/downloads/identity-provider/latest3/shibboleth-identity-provider-3.4.8.tar.gz

# Copy files for installing shibboleth
COPY install.exp .
RUN chmod +x ./install.exp

# ldap.properties attribute-resolver attribute-filter access-control web.xml
# server.xml idp.xml metadata-providers.xml
COPY ldap.properties \
    attribute-resolver.xml \
    attribute-filter.xml \
    access-control.xml \
    web.xml \
    server.xml \
    idp.xml \
    metadata-providers.xml \
    jstl-1.2.jar \
    trustany-ssl-1.0.0.jar \
    start.sh \
    ./

RUN chmod +x start.sh

CMD /shibboleth-resource/start.sh
