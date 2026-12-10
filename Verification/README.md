# 验证证据说明

## 环境

- Xcode 27.1，Swift 6.4 工具链，Swift 语言模式 5.9
- iOS 27.1 模拟器：iPhone 17 Pro（402 × 874 pt）
- watchOS 27.0 SDK（仅编译验证，未找到可用的 watchOS 模拟器运行时）
- Bundle ID：`com.translator.camera.clue`，应用显示名「实时翻译」

## 构建

```bash
# iOS（必须使用 destination 而不是 -sdk iphonesimulator，
# 以便内嵌的 Watch 目标使用 watchsimulator SDK 构建）
xcodebuild -project ReferenceXiongqiupingBtiva.xcodeproj \
  -scheme ReferenceXiongqiupingBtiva \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO build

# watchOS
xcodebuild -project ReferenceXiongqiupingBtiva.xcodeproj \
  -scheme LiveTranslationWatch \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath build/WatchDerivedData CODE_SIGNING_ALLOWED=NO build
```

构建日志：

- `Verification/logs/build-ios.log`（BUILD SUCCEEDED）
- `Verification/logs/build-watch.log`（BUILD SUCCEEDED）

## UI 自动化

`UITests/RouteTests.swift` 覆盖首页、侧边栏、文本翻译、相机示例图/裁剪/OCR、AI 助手、
历史与阅读模式、新闻频道与文章、设置与主题、全屏订阅页、对话模式、AR 降级页、引导页、
PDF 导出分享面板。

- `Verification/logs/ui-tests.log`：10 项核心 UI 测试全部通过（0 failures）。
- `Verification/logs/ui-tests-evidence.log`：为补拍证据单独运行的 5 项测试全部通过。
- `Verification/logs/ui-test-pdf.log`：PDF 导出分享面板测试通过。
- `Verification/logs/ui-test-smoke.log`：最终构建的首页/侧边栏冒烟测试通过。

## 截图

`Verification/screenshots/` 内的截图由 XCUITest 在真实点击流程中截取：

| 文件 | 场景 |
|---|---|
| home-populated.png | 首页（含最近翻译） |
| sidebar-open.png | 侧边栏展开 |
| translate-result.png | 文本翻译结果（含语境信息） |
| camera-unavailable.png | 无摄像头设备的相机页降级 |
| camera-crop.png | 示例图片裁剪页（四角可拖动） |
| camera-ocr-result.png | OCR + 翻译结果面板 |
| chat-empty.png / chat-reply.png | AI 助手空态与回复 |
| history-populated.png | 历史列表 |
| reading-mode.png | 阅读模式 |
| news-empty.png / news-feed.png / news-article.png | 新闻空态、双语列表、文章详情 |
| settings-main.png / settings-theme.png | 设置主页、主题页 |
| paywall-fullscreen.png | 从会员卡进入的全屏订阅页 |
| conversation-mode.png | 对话模式选择覆盖层 |
| conversation-empty.png | 对话页（手动模式） |
| ar-unsupported.png | 模拟器上 AR 不受支持时的降级页 |
| onboarding-welcome.png / onboarding-subscription.png | 首次引导第 1/2 页 |
| pdf-share-sheet.png | PDF 导出后的系统分享面板 |

`translate-result.png` 与 `conversation-empty.png` 为稳定展示视觉状态，使用启动参数
（`-prefillTranslation` / `-openFeature conversation`）复现；对应的真实入口导航由
`ui-tests.log` 中的 test02 / test08 证明，启动参数截图不作为入口证据。

截图 OCR 文本见 `Verification/logs/screenshot-ocr.txt`，用于核对文本可见性、截断与层级。

## 运行时数据

`Verification/runtime-translations.json` 是从模拟器应用容器导出的实际翻译记录，包含文本、
语言、语境信息、收藏状态与时间字段，证明翻译结果已写入本地存储。

## 证据边界与未验证项

1. **无原应用同状态参考图**：仓库和当前环境没有原 IPA 的可运行界面或截图，因此不宣称
   像素级还原；只核对了需求文档给出的字号、圆角、语义色、区域顺序、滚动与固定区域等
   已知约束。空工程 Before/After 不作为还原证据。
2. **云端服务未配置**：Google / Microsoft 翻译、云端 OCR、AI 对话、新闻 API、OpenAI TTS
   均需要项目自有凭据与端点。本构建使用设备端 Vision OCR、Apple 语音识别/合成、内置词典、
   本地规则 AI 与内置新闻样例，界面明确标注「本地引擎」。真实云端质量与延迟未验证。
3. **订阅购买未验证**：StoreKit 2 购买与恢复购买代码已实现，但需要 App Store Connect
   商品与签名配置；模拟器无商品时展示参考价并给出错误提示。购买、恢复与优惠码未验证。
4. **硬件相关功能未验证**：真实相机、ARKit 检测循环、麦克风语音识别只能在真机验证；
   模拟器覆盖了无摄像头/不支持 AR 的降级路径、示例图片裁剪/OCR、文本演示对话。
5. **FaceTime / SharePlay**：主 App 侧有入口、说明与降级文案；Group Activities 权限与
   会话建立需要签名团队配置，本次未启用，未验证通话内实时翻译。
6. **Watch 端**：Watch 目标已构建并内嵌到主 App；watchOS 27 模拟器运行时不可用，
   未执行运行验证。Watch 端使用系统听写输入 + 本地词典；表盘 Complication 需要额外扩展，
   当前构建未包含。
7. **深链**：URL Scheme 已注册，`AppRouter.handle` 已实现 12 条目标路由；`simctl openurl`
   在本机模拟器上未稳定唤起前台页面，因此深链运行态标记为未验证。
8. **App 图标切换**：19 个备选图标已生成并写入 Info.plist；未在自动化中实际切换验证。
