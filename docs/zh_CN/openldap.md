# openLDAP Helm Chart Installation Guide (CN)

## 准备工作

- 确保 Ingress Controller 已安装。
- 如果在 RPM GC 中安装此应用，请在 [Explorer UI 的应用商店中创建 eio-charts 仓库](/docs/zh_CN/README.md)。

## 安装 Helm Chart

在 Explorer UI 下，在 Apps -> Charts 中安装 openldap-stack-ha 应用。

在 Edit Option 界面，可编辑一些常用的配置选项。

![](../images/openldap-1.png)

![](../images/openldap-2.png)

openLDAP **需要**配置 PersistenceVolume，可配置已有的 PVC (`existingClaim`) 或 `storageClass`。若不配置 PersistenceVolume 会部署失败。

----

使用命令行安装：

```sh
$ git clone git@github.com:cnrancher/eio-charts.git
$ cd eio-charts/charts/openldap-stack-ha/<version>/

# 编辑 values.yaml 中的配置文件，设定 persistence
$ vim values.yaml

$ helm install openldap .

# 卸载
$ helm uninstall openldap
```

## 使用

在 Ingress 页面修改 phpopenldap 的 Host，之后访问 `https://<server-ip>/` 前往 phpopenldap 的登录页面，使用默认密码 `admin` 登录。

![](../images/openldap-3.png)

![](../images/openldap-4.png)

**此应用已部署了类型为 NodePort 的 Service，在 Rancher 中添加此 LDAP 服务器时请使用端口 `30389` 或 `30636` (TLS)**。

![](../images/openldap-5.png)

![](../images/openldap-6.png)

### 初始化用户及用户组说明

在Chart中已经默认初始化了一些测试用户，所有用户的密码为 `Rancher@123`。

可用于测试的嵌套用户组关系为：
```
nestgroup1
    | - nesteduser1 [member of nestgroup1]
    | - nestgroup2 [member of nestgroup1]
        | - nesteduser2 [member of nestgroup2]
        | - nestgroup3 [member of nestgroup2]
            | - nesteduser3 [member of nestgroup3]
```

默认的组织和用户/用户组的关系如下：
```
dc=example,dc=org:
    | - ou=rancher
        | - nesteduser1(User,member of group1)
        | - nesteduser2(User,member of group2)
        | - nesteduser3(User,member of group3)
        | - validateadmin(User)
        | - validateuser(User)
        | - nestgroup1(group)
        | - nestgroup2(group)
        | - nestgroup3(group)
        | - ou=shenyang
            | - dev(group)
            | - dev01(User)
            | - dev02(User)
            | - dev03(User)
            | - dev04(User)
        | - ou=shenzhen
            | - qa(group)
            | - qa01(User)
            | - qa02(User)
            | - qa03(User)
            | - qa04(User)
```

### memberOf 模块

本应用已内置了 `memberOf` 模块，与 RPM GC 文档中安装 openLDAP 的步骤不同的是，本应用的 `memberOf` 模块设定的 `olcMemberOfGroupOC` 为 `groupOfUniqueNames` ([参考此 Issue](https://github.com/osixia/docker-openldap/issues/110))，因此在创建组的时候，需要选择 ObjectClass 为 `groupOfUniqueNames` ，否则无法显示 `memberOf`。

![](../images/shibboleth-4.png)

可使用以下命令验证 `memberOf` 是否创建正确：

```sh
ldapsearch -x -LLL -W -D cn=admin,dc=example,dc=org -H ldap:/// -b dc=example,dc=org memberof
```

若出现了以 `memberOf` 开头的行，则表示该用户和组配置正确。

```
dn: uid=xiao1,ou=shenyang,ou=rancher,dc=example,dc=org
memberOf: cn=sales,ou=shenyang,ou=rancher,dc=example,dc=org
```

### 对接 Rancher Prime

本 openLDAP 应用在对接 Rancher 时需要设定以下两个参数，以使用组和嵌套组功能。

- `ObjectClass` 设置为 `groupOfUniqueNames`
- `groupMemberMappingAttribute` 设置为 `uniqueMember`

![](../images/openldap-7.png)

### 修改 ADMIN 密码

执行以下指令修改 OpenLDAP ADMIN 密码：

```bash
# 使用 slappasswd 生成密码 HASH
slappasswd

# 修改 LDAP 密码
ldapmodify -Y EXTERNAL -H ldapi:///
# 输入以下内容，按 `Ctrl-D` 结束。
dn: olcDatabase={1}mdb,cn=config
replace: olcRootPW
olcRootPW: {SSHA}5F9l2Vrw1gUTj5Y0EuXRhLDyQKUV6W4S
```
