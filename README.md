# k-identity-totp

K0492 · 动态验证码验证 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 6238 TOTP 动态验证码计算与防重放校验：支持时间步长、漂移窗口 (-w..+w) 及单步单次防重放保护。

## 架构与安装

根门面 [`identity_totp.k`](identity_totp.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_totp;`：

```sh
k add kense-labs/k-identity-totp --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_totp.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：当前/前后漂移步长验证码、非法码、重放同一步长与超漂移窗口组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
