shibboleth-idp
-----

Usage:

```sh
# Before building, edit 'ldapURL' in ldap.properties
vim ldap.properties

# Edit hostname in install.exp
vim install.exp

# Build docker image
docker build --tag shibboleth-idp .

# Run shibboleth-idp in docker image
export WORKDIR="/shibboleth-resource"

docker run -d \
    -p 80:80 \
    -p 443:443 \
    --privileged \
    --restart=always \
    -v ./install.exp:${WORKDIR}/install.exp \
    --name shibboleth-idp \
    shibboleth-idp
```
