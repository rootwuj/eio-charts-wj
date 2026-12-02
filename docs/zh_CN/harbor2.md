# Harbor V2 Helm Chart Installation Guide (CN)

## 准备工作

- 使用 2 核 4G 以上的虚拟机。
- 确保 Ingress Controller 已安装。
- 如果在 RPM GC 中安装此应用，请在 [Explorer UI 的应用商店中创建 eio-charts 仓库](/docs/zh_CN/README.md)。

## 安装 Helm Chart

在 Rancher Explorer UI 下，在 Apps -> Charts 中安装 **harbor-v2** 应用。

> Harbor V1 和 Harbor V2 为两个不同的应用。

在 Edit Option 界面，可编辑一些常用的配置选项，设置 Harbor 管理员密码等。

![](../images/harbor2-1.png)

若 Harbor 要与 RPM GC 相对接，需要设定 TLS 的 Secret Name。需要注意的是，Harbor V2 的 Helm Char 中设定 Secret 的配置与 Harbor V1 略有不同。

注意修改 `externalURL` 为 Harbor 服务器的IP地址或域名，为了方便测试使用，可设置为 `https://127.0.0.1`。

----

如果需要启用 Persistent Data，需要配置 `existingClaim` 或 `storageClass`。

![](../images/harbor2-2.png)

如果使用已创建好的 PersistentVolumeClaim，则填写 `existingClaim`，如果 `registry`, `chartmuseum` 等其他组件共用同一个 PVC，则需要配置他们的 `subPath`，将各自的文件保存在同一个 PCV 的不同目录里面。

如果不使用已创建好的 PVC，则需要选择已创建的 StorageClass。

----

使用命令行安装：

```sh
$ git clone git@github.com:cnrancher/eio-charts.git
$ cd eio-charts/charts/harbor-v2/<version>/

# 编辑 values.yaml 中的配置文件
## （可选）手动修改 Ingress 的 Host 为 ""
## 修改 externalURL 为 服务器的 IP 地址或域名
## 配置 TLS 的 Secret Name
$ vim values.yaml

$ helm install harbor-v2 .

# 卸载
$ helm uninstall harbor-v2
```

## 使用

1. Chart 安装成功后，首先在 Service -> Ingresses 界面修改 Host。

    访问 `https://<server-ip>/`，使用默认用户名 admin 和密码 `Harbor12345` 登录。

2. 推送本地 docker 镜像到 Harbor 中。

    ![](../images/harbor2-3.png)

    ![](../images/harbor2-4.png)

    ![](../images/harbor2-5.png)
