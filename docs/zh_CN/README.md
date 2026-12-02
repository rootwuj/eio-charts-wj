## 先决条件

eio-charts 仓库支持添加在 Rancher Explorer UI 的应用商店中，除此之外，还支持在未安装 Rancher 的 k3s 服务器上以命令行方式安装。

将 eio-charts 仓库添加至 Rancher Explorer UI 的方法：

![](../images/create-eio-charts-repo-explorer-io.png)

> 因本仓库为私有仓库，请不要使用 `https://github.com/cnrancher/eio-charts` 链接克隆此仓库，而是使用 SSH 协议的 `git@github.com:cnrancher/eio-charts` 链接，[参考 GitHub 声明](https://docs.github.com/en/get-started/getting-started-with-git/about-remote-repositories#cloning-with-https-urls)

- Git Repo URL: `git@github.com:cnrancher/eio-charts.git`
- Git Branch: `main`
- Authentication: 请使用 SSH 密钥的方式进行认证，已创建的 SSH 公钥和私钥可在 `~/.ssh/id_*` 获取，请确保此 SSH 公钥已添加在你的 GitHub 帐号内。

------

### TroubleShooting

OpenLDAP的Chart不能起名为`ldap`，否则会导致服务启动失败。
关联issue：https://github.com/osixia/docker-openldap/issues/482

## 使用文档

以下为本仓库维护的 Helm Chart 以及 AD Server AWS AMI 的中文使用文档。

- [Harbor V1 Helm Chart Installation Guide](harbor1.md)
- [Harbor V2 Helm Chart Installation Guide](harbor2.md)
- [openLDAP Helm Chart Installation Guide](openldap.md)
- [Keycloak Helm Chart Installation Guide](keycloak.md)
- [shibboleth-idp Helm Chart Installation Guide](shibboleth-idp.md)
- [CAS Server Helm Chart Installation Guide](cas-server.md)
- [AD Server AMI Usage Guide](ad-server.md)