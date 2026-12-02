# shibboleth-idp Helm Chart Installation Guide (CN)

## 准备工作

- 确保 Ingress Controller 已安装。
- 如果在 RPM GC 中安装此应用，请在 [Explorer UI 的应用商店中创建 eio-charts 仓库](/docs/zh_CN/README.md)。
- 本应用需要与 openLDAP 对接，在安装此应用之前请先安装本仓库的 [openLDAP](openldap.md) 应用。

## 以 Helm Chart 方式部署

在 Explorer UI 下，在 Apps -> Charts 中安装 shibboleth-idp 应用。

![](../images/shibboleth-1.png)

1. 首先，编辑 `ldap.properties` 配置 LDAP URL，如果你的 LDAP 服务器并非从 `eio-charts` 安装的 LDAP 服务器，请更新 `ldap.properties` 配置文件中的 `baseDN`, `bindDN`, `dnFormat` 以及 `bindCredential` 等其他连接 LDAP 服务器的配置。
    > eio-charts 中安装的 openldap server 的 LDAP 服务默认端口号为 `30389`。
    >
    > 如果 eio-charts 的 openLDAP 和 shibboleth 应用安装在同一个 k8s Node 节点上，请勿使用 `127.0.0.1` IP 地址，而是填写该节点的 IP 地址。
2. 编辑 `install.exp` 设定 shibboleth-idp 服务器的 Hostname，默认 Hostname 为 `shibboleth.tangstone.store`，如有需要请将其更改为你的服务器域名。
3. 在安装 Helm Chart 之前，首先在 Rancher 中配置好 shibboleth 登录认证，这样才可以下载 Rancher 的 metadata XML 文件，否则下载的文件为 404。

    1. 首先配置 shibboleth 登录认证并保存。

        > 可以使用 `openssl req -x509 -newkey rsa:2048 -keyout myservice.key -out myservice.cert -days 365 -nodes -subj "/CN=myservice.example.com"` 生成私钥。

        ![](../images/shibboleth-2.png)

        > 首次配置时可以先使用此 Metadata XML 以启用 Rancher 的 Shibboleth 认证，之后再执行下方 Curl 指令下载 `rancher-metadata.xml`，否则下载时会 404 报错。

        ```xml
        <md:EntityDescriptor entityID="https://1.1.1.1:8443/auth/realms/myrealm"
            xmlns:md="urn:oasis:names:tc:SAML:2.0:metadata" 
            xmlns:saml="urn:oasis:names:tc:SAML:2.0:assertion" 
            xmlns:ds="http://www.w3.org/2000/09/xmldsig#" />
        ```

    2. 之后执行以下命令下载 RPM GC metadata xml 文件，将其复制，粘贴在安装 shibboleth-idp Helm Chart 的 `rancher-metadata.xml` 文本框中。

        ```sh
        curl --insecure https://<rancher-server>/v1-saml/shibboleth/saml/metadata -o ./rancher-metadata.xml
        ```
4. 安装 Helm chart，在安装成功后，可访问 `http://<shibboleth-server>/idp` 验证安装是否成功。

## 使用命令行安装

```sh
$ git clone git@github.com:cnrancher/eio-charts.git
$ cd eio-charts/charts/shibboleth-idp/<version>/

# 编辑 values.yaml 中的配置文件
# 编辑 ldapProperties, installExp, rancherMetadataXML
$ vim values.yaml

$ helm install shibboleth-idp .

# Visit: http://<server-ip>/idp

# 卸载
$ helm uninstall shibboleth-idp
```

## 使用

此应用默认已开启了 Host 为空字符串的 Ingress 服务，应用部署好之后访问 `http://<shibboleth-server>/idp`，可验证 IDP 服务部署成功。

### 注意事项

在对接 RPM GC 之前，首先需要在 openLDAP 创建用户和组，需要注意的是，如果你使用本仓库的 openldap 应用部署的 LDAP server，在创建用户组的时候需要选择的 ObjectClass 为 `groupOfUniqueNames` ，因为 eio-charts 仓库中的 openLDAP 服务器的 `memberOf` 模块设定的 `olcMemberOfGroupOC` 为 `groupOfUniqueNames` ([参考此 Issue](https://github.com/osixia/docker-openldap/issues/110))。

![](../images/shibboleth-4.png)

可通过 `kubectl exec -it <shibboleth-server-pod> -- bash` 进入 Shibboleth 容器中，执行以下命令，验证 shibboleth 是否与 openldap 服务器对接成功，以及你的 openLDAP 用户和组创建是否正确。

```sh
cd /opt/shibboleth-idp/bin
./aacli.sh -n <username> --configDir=/opt/shibboleth-idp/conf -r http://openldap.example.org/idp
```

如果出现类似以下内容，并出现了 `memberOf`，则表示配置正确。

![](../images/shibboleth-3.png)

### 对接 Rancher

在 shibboleth 服务器的容器内，将 `/opt/shibboleth-idp/metadata/idp-metadata.xml` 的内容拷贝至 Rancher 的 `Metadata XML`。

![](../images/shibboleth-5.png)

之后点击右下角的 `Enable`，将自动跳转至 shibboleth idp 登录界面，此时可使用已创建的 LDAP 用户名和密码进行登录。

![](../images/shibboleth-6.png)

![](../images/shibboleth-7.png)

## Notes

- 若遇到下图的报错，请重新下载 `rancher-metadata.xml` 文件，之后重新安装 shibboleth-idp 应用时，填写新的 `rancher-metadata.xml` 配置文件。

    ![](../images/shibboleth-8.png)

    可打开容器内的 `/opt/shibboleth-idp/metadata/` 目录，确保 `rancher-metadata.xml` 已存在，并确保 `/opt/shibboleth-idp/conf/metadata.xml` 中添加了以下的配置文件：

    ```xml
    <MetadataProvider id="LocalEntityMetadata" xsi:type="FilesystemMetadataProvider"
                  metadataFile="/opt/shibboleth-idp/metadata/rancher-metadata.xml"/>
    ```

- 若遇到下图的报错：

    ![](../images/shibboleth-9.png)

    请确保本 Helm Chart 的 Docker 镜像在 Apache Tomcat 服务的 `server.xml` 配置文件中添加了 `RemoteIpValve` 配置。

    ```xml
    <Valve className="org.apache.catalina.valves.RemoteIpValve"
                    protocolHeader="X-Forwarded-Proto"
                    internalProxies="10\.\d+\.\d+\.\d+|192\.168\.\d+\.\d+|169\.254\.\d+\.\d+|127\.\d+\.\d+\.\d+|172\.(1[6-9]|2[0-9]|3[0-1])\.\d+\.\d+"
               />
    ```

- 若 Apache Tomcat 启动出现问题，可访问 `/apache-tomcat/logs` 目录获取相关日志，若 IDP 认证出现问题可访问 `/opt/shibboleth-idp/logs` 获取相关日志。
