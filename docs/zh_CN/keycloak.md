# KeyCloak Helm Chart Installation Guide (CN)

## 准备工作

- 确保 Ingress Controller 已安装。
- 如果在 RPM GC 中安装此应用，请在 [Explorer UI 的应用商店中创建 eio-charts 仓库](/docs/zh_CN/README.md)。

## 安装 Helm Chart

Edit Options 页面，可配置 Chart 的常用设置。

![](../images/keycloak-1.png)

![](../images/keycloak-2.png)

![](../images/keycloak-3.png)

默认用户名为 `admin`, 密码为 `keycloak`。

----

使用命令行安装：

```sh
$ git clone git@github.com:cnrancher/eio-charts.git
$ cd eio-charts/charts/keycloak/<version>/

# 可选：编辑 values.yaml 中的配置文件
## 修改 Ingress 服务的 Host
$ vim values.yaml

$ helm install keycloak .

# 卸载
$ helm uninstall keycloak
```

## 使用

应用部署完毕后，访问 `https://<server-ip>/` ，使用默认用户名 `admin` 密码 `keycloak` 登录。

本 Chart 的 Keycloak 版本为 17.0.1，本文档中配置 keycloak 的教程请参考：<https://gist.github.com/PhilipSchmid/506b33cd74ddef4064d30fba50635c5b>

> 若上述链接无法打开或教程出现了改动，本仓库保留了一份[上述教程的归档](./keycloak-rancher-en.md)。

需要注意的是：在创建 Client 时，请将 `Client Signature Required` 设置为 `OFF`，否则在配置登录认证时，Keycloak 会提示 `We’re sorry, invalid requester`, 错误日志 `request validation failed: org.keycloak.common.VerificationException: SigAlg was null`。

![](../images/keycloak-4.png)

![](../images/keycloak-5.png)

## Others

若此 Chart 应用在非测试环境中，本 Chart 有一个可选的依赖为 postgresql，若该应用需要在多集群中部署，需要开启 postgresql 选项并编辑 `values.yaml`，postgresql 需要配置 PersistentVolume。

有关 postgresql 的配置介绍[参考此处](https://github.com/codecentric/helm-charts/tree/master/charts/keycloak#database-setup)。