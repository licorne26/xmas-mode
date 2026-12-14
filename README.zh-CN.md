<h1 align="center">xmas-mode</h1>
<p align="center">用一句话给网站和 SwiftUI 应用加上圣诞装饰。</p>
<p align="center">
  <a href="#快速开始">快速开始</a> ·
  <a href="https://licorne26.github.io/xmas-mode/">在线体验</a> ·
  <a href="docs/integration.md">指南</a> ·
  <a href="README.md">English</a>
</p>

[![CoachKova 官网和 SwiftUI 示例中的落雪、彩灯与圣诞帽](docs/showcase.gif)](https://licorne26.github.io/xmas-mode/)

<p align="center"><sub>演示选用 <a href="https://coachkova.com/">CoachKova</a>，一款用 iPhone 摄像头记录训练次数、检查动作的健身应用。</sub></p>

## 快速开始

在项目目录中用 [skills CLI](https://github.com/vercel-labs/skills) 安装。

```sh
npx skills add licorne26/xmas-mode
```

打开项目，任选一条指令试试。

**Codex**

```text
$xmas-mode 给首页加一点小雪。
给 Logo 戴上圣诞帽，
把开关放到设置里。
```

**Claude Code**

```text
/xmas-mode 在导航栏下挂彩灯，
给价格卡片加积雪。
结账页保持原样。
```

全局安装可在命令末尾加 `-g`。也可以把 [skill 文件夹](skills/xmas-mode) 手动复制到
`~/.agents/skills/` 或 `~/.claude/skills/`。

## 项目会有哪些变化

编码助手会复制一个无第三方依赖的文件，启用你选择的效果，标记需要装饰的元素。原有的字体、配色和布局都会保留。

**Web** · [JavaScript](skills/xmas-mode/references/web/xmas-mode.js) · [严格 CSP 用的 CSS](skills/xmas-mode/references/web/xmas-mode.css) · [框架示例](skills/xmas-mode/references/web/frameworks.md)<br>
在网址末尾添加 `?xmas=on` 即可预览。
网站开了严格的内容安全策略（`style-src 'self'`）也能用：另外引入这个 CSS 文件，或者用 nonce。

**SwiftUI** · [Swift 源码](skills/xmas-mode/references/swiftui/XmasMode.swift)<br>
支持 iOS 16+、macOS 13+ 和 visionOS。在 Xcode 中添加启动参数 `-xmasMode on` 即可预览。

- **自动过季**。按设备当地时间，从 12 月 1 日显示至次年 1 月 6 日。
- **记住选择**。用户关闭装饰后，预览模式也会尊重这个设置。
- **减少动态效果**。系统开启此选项时，停止落雪和闪烁，保留静态灯串、帽子和积雪。
- **保留交互**。装饰层不接收点击，也不会被屏幕阅读器读出。

Compose、Flutter 和 React Native 需要另行实现，可参考[移植说明](skills/xmas-mode/references/porting.md)。

## 开发

[运行示例](docs/examples.md) · [配置和移除装饰](docs/integration.md) · [运行测试](CONTRIBUTING.md)

代码使用 [MIT 许可](LICENSE)。CoachKova 品牌和产品图片为演示素材。
