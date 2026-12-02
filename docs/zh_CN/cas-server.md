# CAS Server Helm Chart Installation Guide (CN)

## 准备工作

- **建议使用 4核 8G 以上的虚拟机运行 CAS Server**。
- 系统需要安装 **Java 11** (CAS 6.5.6 版本需要 JDK 11)，以及 `kubectl` 并配置 `kubeconfig`。
- 安装 Ingress Controller。
- 如果在 RPM GC 中安装此应用，请在 [Explorer UI 的应用商店中创建 eio-charts 仓库](/docs/zh_CN/README.md)。

```sh
sudo apt install openjdk-11-jdk
```

在安装 Helm Chart 之前，首先需要将此项目克隆到本地，使用脚本生成 secrets 导入到 k8s集群中。

```sh
git clone git@github.com/cnrancher/eio-charts.git
cd eio-charts/cas-initializr/

# export KUBECONFIG=${HOME}/.kube/config
./getcas.sh
```

之后运行 `kubectl get secrets` 检查 secrets 是否已导入。

```sh
kubectl get secrets
NAME                     TYPE                DATA   AGE
cas-server-ingress-tls   kubernetes.io/tls   2      9s
cas-server-keystore      Opaque              1      9s
```

## 安装 Helm Chart

在 Explorer UI 下，在 Apps -> Charts 中安装 cas-server 应用。

在 Edit Option 界面，可编辑一些常用的配置选项，可设置 CAS 镜像的版本信息以及服务器配置。

> 此 Helm Chart 使用的 Docker 镜像为自行构建的包含了 LDAP 模块的 CAS 镜像: `hxstarrys/cas:6.5.6`

若需要 CAS Server 与 LDAP 对接，则修改 LDAP 相关的配置。

![](../images/cas-1.png)

除此之外，在 `values.yaml` 中，可编辑 `cas.properties`，修改更多有关 LDAP 相关的配置：

![](../images/cas-1.2.png)

CAS 与 LDAP 相对接的详细参数请参照 [CAS 官方文档](https://apereo.github.io/cas/6.5.x/authentication/LDAP-Authentication.html)。

----

使用命令行安装：

```sh
# Install openjdk-11
$ sudo apt install openjdk-11-jdk

# Clone repository
$ git clone git@github.com:cnrancher/eio-charts.git

# Generate TLS Certificate secret
$ cd eio-charts/cas-initializr/
export KUBECONFIG=${HOME}/.kube/config
./getcas.sh

# Install chart
$ cd ../charts/cas-server/<version>/

# 可选：编辑 values.yaml 中的配置文件
$ vim values.yaml

$ helm install cas-server .

# 卸载
$ helm uninstall cas-server
```

## 使用

CAS 应用已创建了默认的 Ingress 服务，Host 为空。

访问 `https://<server>/cas/login`，可使用默认的用户名和密码 `casuser`, `Mellon` 登录到 CAS 认证服务器。

访问 `https://<server>/cas-management`，会自动跳转到 helokuapp 的 CAS 认证服务器进行登录，可使用默认用户名密码 `casuser`, `Mellon` 登录。

### RPM GC 添加已部署的 CAS 认证服务器

在 RPM GC 的认证界面选择 CAS，填写 CAS 服务器的信息。

![](../images/cas-2.png)

> 默认情况下，不需要启用 https 链接，若开启 https 链接则需要配置与域名相对应的 TLS 密钥，需要在 “准备工作” 生成密钥时编辑脚本，并将服务器的 IP 地址绑定在一个域名下面。

点击 “启用” 后，跳转到 CAS 认证服务的登录界面，使用默认用户名密码登录即可。

![](../images/cas-3.png)

![](../images/cas-4.png)

若将 CAS 与 LDAP 对接后，在登录时可使用 LDAP 中已创建的用户名和密码进行登录。

![](../images/cas-5.png)
