# 改名吧

面向新生儿起名与成人改名的 iOS App。结合八字五行、三才五格、生肖、字义与音律给出候选名，界面走简洁的中式纸感风格。

## 功能

- 新生儿起名 / 成人改名
- 公历生日 + 时间近似排八字，计算五行喜用
- 三才五格、音律、生肖、独特度综合评分
- 每批 12 个候选名，支持换一批、详解、收藏
- 成人模式可按现用名“承旧名一字”
- 纯本地计算，不联网，不上传数据
- 免费 10 次；StoreKit 非消耗型内购 ¥2 永久解锁

## 构建

仓库带 GitHub Actions 工作流：

1. `xcodegen generate`
2. `xcodebuild` 生成 unsigned app
3. `codesign --force --deep --sign -` 做 ad-hoc 签名
4. 打包为 `Gaimingba.ipa`
5. 发布到 GitHub Releases

在 Actions 页面可下载 artifact；每次 `main` 分支构建也会生成一个 Release。

## TrollStore 安装

下载 Release 里的 `Gaimingba.ipa`，分享或保存到 TrollStore 打开即可。

- Bundle ID：`com.yg.gaimingba`
- 架构：arm64
- 最低系统：iOS 15.0
- 签名：ad-hoc（TrollStore 可直接安装）

## 说明

命理、五格与生肖部分依据传统姓名文化规则进行本地推算，仅供起名参考。
