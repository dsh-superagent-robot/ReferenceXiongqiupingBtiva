import XCTest

final class RouteTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-resetTranslations", "-resetUsage", "-testLanguages", "-seedDemoData", "-uiTestFast", "-resetConversationMode", "-resetNewsSources"]
        app.launch()
        XCTAssertTrue(app.buttons["home-translate"].waitForExistence(timeout: 12), "首页未加载")
    }

    override func tearDownWithError() throws {
        app.terminate()
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func openSidebar(_ identifier: String) {
        let menu = app.buttons["menuButton"]
        XCTAssertTrue(menu.waitForExistence(timeout: 6))
        menu.tap()
        let item = app.buttons[identifier]
        XCTAssertTrue(item.waitForExistence(timeout: 5), "侧边栏缺少 \(identifier)")
        if !item.isHittable {
            app.swipeUp()
        }
        if identifier == "sideMenu-history" {
            item.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)).tap()
        } else {
            item.tap()
        }
    }

    func test01_HomeAndSidebar() throws {
        XCTAssertTrue(app.buttons["home-camera"].exists)
        XCTAssertTrue(app.buttons["home-chat"].exists)
        capture("home-populated")

        app.buttons["menuButton"].tap()
        XCTAssertTrue(app.buttons["sideMenu-translate"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["sideMenu-news"].exists)
        capture("sidebar-open")
        app.buttons["sideMenu-home"].tap()
    }

    func test02_TranslateResult() throws {
        app.buttons["home-translate"].tap()
        let input = app.textViews["translateInput"]
        XCTAssertTrue(input.waitForExistence(timeout: 6))
        input.tap()
        input.typeText("Hello, how are you?")
        app.buttons["translateButton"].tap()

        let result = app.staticTexts["你好，你好吗？"]
        XCTAssertTrue(result.waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["语境信息"].waitForExistence(timeout: 8))
        capture("translate-result")
    }

    func test03_CameraSampleOCR() throws {
        openSidebar("sideMenu-camera")
        let sample = app.buttons["cameraSampleButton"]
        XCTAssertTrue(sample.waitForExistence(timeout: 8), "相机页未加载")
        capture("camera-unavailable")

        sample.tap()
        let cropTranslate = app.buttons["cropTranslateButton"]
        XCTAssertTrue(cropTranslate.waitForExistence(timeout: 6), "裁剪页未加载")
        capture("camera-crop")
        cropTranslate.tap()

        XCTAssertTrue(app.staticTexts["识别到的原文 · 英语"].waitForExistence(timeout: 20), "OCR 结果未出现")
        capture("camera-ocr-result")
    }

    func test04_ChatReply() throws {
        openSidebar("sideMenu-chat")
        XCTAssertTrue(app.staticTexts["有什么可以帮你？"].waitForExistence(timeout: 6))
        capture("chat-empty")

        let input = app.textFields["chatInput"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.tap()
        input.typeText("你好")
        app.buttons["chatSend"].tap()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "你好！我可以帮你")).firstMatch.waitForExistence(timeout: 12), "AI 回复未出现")
        capture("chat-reply")
    }

    func test05_HistoryAndReadingMode() throws {
        openSidebar("sideMenu-history")
        XCTAssertTrue(app.staticTexts["历史记录"].waitForExistence(timeout: 8))
        capture("history-populated")
        let first = app.otherElements["historyRow"].firstMatch
        let firstText = app.staticTexts["Hello, how are you?"].firstMatch
        if firstText.waitForExistence(timeout: 3) {
            firstText.tap()
        } else {
            XCTAssertTrue(first.waitForExistence(timeout: 5))
            first.tap()
        }
        XCTAssertTrue(app.staticTexts["阅读模式"].waitForExistence(timeout: 8))
        capture("reading-mode")
    }

    func test06_NewsChannelsAndArticle() throws {
        openSidebar("sideMenu-news")
        XCTAssertTrue(app.staticTexts["还没有选择频道"].waitForExistence(timeout: 6))
        capture("news-empty")

        app.buttons["选择频道"].tap()
        let associated = app.staticTexts["Associated Press"].firstMatch
        XCTAssertTrue(associated.waitForExistence(timeout: 6))
        associated.tap()
        app.buttons["完成"].tap()

        let title = app.staticTexts["多座城市试行周末无车日以减少污染"].firstMatch
        XCTAssertTrue(title.waitForExistence(timeout: 8))
        capture("news-feed")
        title.tap()
        XCTAssertTrue(app.staticTexts["新闻阅读"].waitForExistence(timeout: 6))
        capture("news-article")
    }

    func test07_SettingsThemeAndPaywall() throws {
        openSidebar("sideMenu-settings")
        XCTAssertTrue(app.buttons["settingsMembership"].waitForExistence(timeout: 8))
        capture("settings-main")

        app.buttons["settingsRow-主题"].tap()
        XCTAssertTrue(app.staticTexts["外观模式"].waitForExistence(timeout: 6))
        capture("settings-theme")
        app.navigationBars.buttons.firstMatch.tap()

        app.buttons["settingsMembership"].tap()
        XCTAssertTrue(app.buttons["paywallClose"].waitForExistence(timeout: 8))
        capture("paywall-fullscreen")
        app.buttons["paywallClose"].tap()
    }

    func test08_ConversationModeAndPage() throws {
        openSidebar("sideMenu-conversation")
        let manual = app.buttons["conversationMode-manual"]
        if manual.waitForExistence(timeout: 5) {
            capture("conversation-mode")
            manual.tap()
            sleep(1)
            XCTAssertFalse(app.staticTexts["选择对话模式"].exists)
        }
        XCTAssertTrue(app.staticTexts["pageTitle-对话翻译"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["开始一段对话"].waitForExistence(timeout: 6))
        capture("conversation-empty")
    }

    func test09_ARPage() throws {
        openSidebar("sideMenu-ar")
        XCTAssertTrue(app.staticTexts["此设备暂不支持 AR"].waitForExistence(timeout: 8))
        capture("ar-unsupported")
    }

    func test10_Onboarding() throws {
        app.terminate()
        app.launchArguments = ["-resetOnboarding"]
        app.launch()
        XCTAssertTrue(app.buttons["onboardingSkip"].waitForExistence(timeout: 8))
        capture("onboarding-welcome")
        app.buttons["onboardingContinue"].tap()
        XCTAssertTrue(app.staticTexts["解锁全部翻译能力"].waitForExistence(timeout: 8))
        capture("onboarding-subscription")
        app.buttons["onboardingSkip"].tap()
        XCTAssertTrue(app.buttons["home-translate"].waitForExistence(timeout: 8))
    }

    func test11_PDFExportShareSheet() throws {
        openSidebar("sideMenu-settings")
        XCTAssertTrue(app.buttons["settingsMembership"].waitForExistence(timeout: 8))
        let export = app.buttons["settingsRow-导出全部 PDF"]
        XCTAssertTrue(export.waitForExistence(timeout: 5))
        if !export.isHittable { app.swipeUp() }
        export.tap()
        let share = app.otherElements["ActivityListView"]
        let copy = app.buttons["Copy"]
        let copyCN = app.buttons["拷贝"]
        let appeared = share.waitForExistence(timeout: 10) || copy.waitForExistence(timeout: 3) || copyCN.waitForExistence(timeout: 3)
        XCTAssertTrue(appeared, "PDF 分享面板未出现")
        capture("pdf-share-sheet")
    }
}
