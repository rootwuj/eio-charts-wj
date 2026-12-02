# AD Server AWS AMI Usage Guide (CN)

## 使用方法

### 获取 AMI 镜像

Active Directory 的 AWS AMI 可在 ap-northeast-1 (Tokyo) 区获得：

![](../images/ad-server-3.png)

### 使用微软远程桌面连接至服务器

默认管理员帐号 `Administrator`, 密码 `Rancher@123456!@#$%^`。

安全起见，登录后请使用 `net user Administrator "new_password"` 命令修改密码。

登录服务器后，在 **Server Manager -> Tools -> Active Directory Users and Computers** 中，可设定用户和组织，此镜像默认的 Root domain name 为 `rancher.work`，密码为 `Rancher123456`。

![](../images/ad-server-1.png)

在 SUSE 组织中增加了 Shenyang/Shenzhen 的组织，同时设定了一些用于测试的用户及用户组。所有用户的密码为 `Rancher123456`。

增加了用户组单独的 Permissions 组织，用于区分用户搜索起点与用户组搜索起点。

增加了一些模拟用户数据的组织及用户、用户组。

![](../images/ad-server-2.png)

可用于测试的嵌套用户组关系为：
```
group1
    | - test01 [member of group1]
    | - group2 [member of group1]
        | - test02 [member of group2]
        | - group3 [member of group2]
            | - test03 [member of group3]
```

默认的组织和用户/用户组的关系如下：
```
SUSE(org):
    | - Shenyang(Org)
        | - test01(User,member of group1)
        | - test02(User,member of group2)
        | - test03(User,member of group3)
        | - test04(User)
        | - starry(User)
        | - jacie(User)
    | - Shenzhen(Org)
        | - dev01(User,member of qa1)
        | - dev02(User,member of qa1)
        | - dev03(User,member of qa2)
        | - dev04(User,member of qa2)
Permissions(org):
    | - group1(group)
    | - group2(group)
    | - group3(group)
    | - QATeam(org)
        | - qa1(group)
        | - qa2(group)
    | - 项目(org)
        | - test(group)
        | - manager(group)
        | - dev(group)
北京分公司(org):
    | - IT部
        | - 1101125(User)
        | - 1101123(User)
    | - 研发部
        | - 1101124(User)
外包团队(org):
    | - 项目团队1(org)
        | - 2201112(User,member of dev)
        | - 2201113(User,member of dev)
        | - QA(org)
            | - 2201113(user,member of test)
    | - 项目团队2(org)
        | - 3301112(user,member of manager)
        | - 3301114(user,member of dev)
    | - IT团队(org)
        | - 2201144(user,member of manager)
```

### 配置 Rancher 登录认证

![](../images/ad-server-4.png)

![](../images/ad-server-5.png)

![](../images/ad-server-6.png)
