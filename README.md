# BaoAuxDylib — 悬浮功能页、抓包日志

目标样本：`球球大作战-送专属定制嘉年华 19.7.6.ipa`，标识 `com.juzi.balls`，Unity IL2CPP `global-metadata.dat` v31。

## 已实现的界面

- 可拖动悬浮球 `A`，点击展开/收起功能页。
- 「分身快速粘合」开关和节流间隔滑杆（40–400 ms）。
- 「快速吐球（连续触发）」开关和节流间隔滑杆（40–250 ms）。
- 「抓包日志」开关，默认开启；收起面板不关闭抓包。页面实时显示日志，支持清空、导出文件和手动测试。
- 抓包模块钩住进程内 `connect/send/recv`，记录时间、文件描述符和最多 768 字节的十六进制摘要。设置持久化到 `NSUserDefaults`，日志路径是应用容器 `Library/Application Support/BaoAux/capture.log`。

## 当前边界

- 两个玩法开关目前只保存设置，并接入独立可测试的节流门 `aux_core.c`。游戏内 IL2CPP 方法尚未在真机建立对象寻址和调用验证，因此不能宣称已经改变服务端结算。
- 抓包是进程内 Socket 摘要，不是 HTTPS 明文解密器。TLS 数据会记录为十六进制；连接信息会记录，字段解析需要后续结合游戏协议。
- 当前 Linux 环境没有 iOS SDK / arm64 Mach-O 链接器，所以不能在此生成可安装的 `.dylib` 或签名 IPA。源文件已提供 Theos/iOS SDK 构建目标，真机需在 Xcode/Theos 环境编译、签名、打包并在授权测试设备上验证。

## 构建

在装有 iPhoneOS SDK 的 macOS/Theos 环境：

```sh
cd bao_aux
make
```

产物为 `out/BaoAuxDylib.dylib`。需要把动态库加载到 `com.juzi.balls` 进程中，并确保设备已安装 Substrate、Substitute 或 ElleKit。若采用注入 IPA 路线，需配置 Mach-O load command 和对应签名。

本机已通过：

- `aux_test`：分身/吐球 40 ms 节流边界、Authorization 请求头脱敏、十六进制摘要格式；结果为 `aux_core: PASS`。
- `make -n`：构建命令已生成。


## Git 打包

仓库包含 Theos `Makefile`、deb 控制文件、进程过滤 plist 和 GitHub Actions 工作流。推送到 GitHub 后，在 Actions 运行 **Build BaoAux**，完成后下载 `BaoAux-iphoneos-arm` artifact。当前工作流需要仓库所有者配置 GitHub 托管运行器；未推送前不会产生包。
