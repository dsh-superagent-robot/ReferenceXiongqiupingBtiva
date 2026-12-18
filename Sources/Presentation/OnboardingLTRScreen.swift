// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct OnboardingPageIndicatorLTR: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let currentLTR: Int
    let totalLTR: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<totalLTR, id: \.self) { indexLTR in
                Capsule()
                    .fill(indexLTR == currentLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrLabelTertiary, schemeLTRValue: colorSchemeLTR))
                    .frame(width: indexLTR == currentLTR ? 22 : 7, height: 7)
                    .animation(.easeInOut(duration: 0.2), value: currentLTR)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("引导页 \(currentLTR + 1)/\(totalLTR)")
    }
}

struct OnboardingLTRScreen: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let onFinishLTR: () -> Void

    @State private var pageLTR = 0

    var body: some View {
        ZStack {
            LTRBackgroundView()
            TabView(selection: $pageLTR) {
                OnboardingFeaturePageLTR(
                    illustrationLTR: .translateLTR,
                    eyebrowLTR: "文本翻译",
                    titleLTR: "一句话，\n看懂整个世界",
                    messageLTR: "支持 36 种常用语言，自动检测、实时翻译、音译与语境信息一屏掌握。",
                    onContinueLTR: { withAnimation { pageLTR = 1 } }
                )
                .tag(0)

                OnboardingFeaturePageLTR(
                    illustrationLTR: .cameraVoiceLTR,
                    eyebrowLTR: "相机翻译",
                    titleLTR: "镜头对准，\n文字马上翻译",
                    messageLTR: "拍下菜单、路牌或文档，图片中的文字立刻变成你的语言。",
                    onContinueLTR: { withAnimation { pageLTR = 2 } }
                )
                .tag(1)

                SubscriptionLTRContent(
                    sourceLTR: "onboarding",
                    showsCloseLTR: true,
                    showsOnboardingIndicatorLTR: true,
                    onboardingPageLTR: 2,
                    onCloseLTR: onFinishLTR,
                    onPurchasedLTR: onFinishLTR
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .bottom)

            if pageLTR < 2 {
                VStack {
                    OnboardingPageIndicatorLTR(currentLTR: pageLTR, totalLTR: 3)
                        .padding(.top, 8)
                    Spacer()
                }
                .allowsHitTesting(false)
            }
        }
        .task {
            #if DEBUG
            let argumentsLTR = ProcessInfo.processInfo.arguments
            if let indexLTR = argumentsLTR.firstIndex(of: "-ltrOnboardingPage"), indexLTR + 1 < argumentsLTR.count,
               let pageValueLTR = Int(argumentsLTR[indexLTR + 1]) {
                pageLTR = min(2, max(0, pageValueLTR))
            }
            #endif
            if subscriptionLTR.productsLTR.isEmpty {
                await subscriptionLTR.loadLTR()
            }
        }
    }
}

private enum OnboardingIllustrationKindLTR: Equatable {
    case translateLTR
    case cameraVoiceLTR
}

private struct OnboardingFeaturePageLTR: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let illustrationLTR: OnboardingIllustrationKindLTR
    let eyebrowLTR: String
    let titleLTR: String
    let messageLTR: String
    let onContinueLTR: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 18)
            Group {
                switch illustrationLTR {
                case .translateLTR:
                    TranslateOnboardingIllustrationLTR()
                case .cameraVoiceLTR:
                    CameraOnboardingIllustrationLTR()
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 22)

            VStack(spacing: 12) {
                Text(eyebrowLTR)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .tracking(1.2)
                    .textCase(.uppercase)
                Text(titleLTR)
                    .font(.system(size: 31, weight: .bold))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                Text(messageLTR)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 22)

            Spacer(minLength: 18)

            VStack(spacing: 12) {
                LTRPrimaryButton(titleLTR: "继续", symbolLTR: "arrow.right", actionLTR: onContinueLTR)
                Text("第 \(illustrationLTR == .translateLTR ? 1 : 2) 页，共 3 页")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
        .padding(.top, 30)
        .padding(.bottom, 8)
    }
}

private struct TranslateOnboardingIllustrationLTR: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.92),
                            themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR).opacity(0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle().fill(.white.opacity(0.13)).frame(width: 190, height: 190).offset(x: 120, y: -80)
            Circle().fill(.white.opacity(0.08)).frame(width: 110, height: 110).offset(x: -130, y: 95)
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 5) {
                        Text("中文").font(.system(size: 10, weight: .bold))
                        Image(systemName: "arrow.right").font(.system(size: 8, weight: .bold))
                        Text("English").font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(.white.opacity(0.7))
                    Text("你好，世界")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Hello, world")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.88))
                    HStack(spacing: 4) {
                        Image(systemName: "waveform")
                        Text("你好，世界")
                    }
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                VStack(spacing: 7) {
                    ForEach(["Hello", "谢谢", "Gracias", "こんにちは"], id: \.self) { wordLTR in
                        Text(wordLTR)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.16), in: Capsule())
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 22)
        }
        .frame(height: 330)
        .shadow(color: themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.25), radius: 26, y: 16)
    }
}

private struct CameraOnboardingIllustrationLTR: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            themeLTR.colorLTR(.ltrActionGreen, schemeLTRValue: colorSchemeLTR).opacity(0.9),
                            themeLTR.colorLTR(.ltrActionBlue, schemeLTRValue: colorSchemeLTR).opacity(0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle().fill(.white.opacity(0.12)).frame(width: 180, height: 180).offset(x: -120, y: -70)
            Circle().fill(.white.opacity(0.08)).frame(width: 120, height: 120).offset(x: 130, y: 100)

            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.black.opacity(0.22))
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 20, weight: .semibold))
                            Text("对准文字")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(.white.opacity(0.8))
                        HStack(spacing: 8) {
                            ForEach(0..<14, id: \.self) { indexLTR in
                                Capsule()
                                    .fill(.white.opacity(0.7))
                                    .frame(width: 3, height: CGFloat(12 + (indexLTR % 5) * 7))
                            }
                        }
                        HStack(spacing: 5) {
                            Text("こんにちは")
                            Image(systemName: "arrow.right")
                            Text("你好")
                        }
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.2), in: Capsule())
                    }
                    .padding(16)
                    .overlay(alignment: .topLeading) {
                        cornerMarkLTR()
                    }
                    .overlay(alignment: .topTrailing) {
                        cornerMarkLTR().rotationEffect(.degrees(90))
                    }
                    .overlay(alignment: .bottomLeading) {
                        cornerMarkLTR().rotationEffect(.degrees(-90))
                    }
                    .overlay(alignment: .bottomTrailing) {
                        cornerMarkLTR().rotationEffect(.degrees(180))
                    }
                }
                .frame(height: 176)
                .padding(.horizontal, 18)

                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                    Text("拍照即译，自动识别文字")
                        .font(.system(size: 10, weight: .semibold))
                    Spacer()
                    Text("相机翻译")
                        .font(.system(size: 9, weight: .bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.white.opacity(0.2), in: Capsule())
                }
                .foregroundStyle(.white.opacity(0.9))
                .padding(.horizontal, 22)
                .padding(.bottom, 18)
            }
        }
        .frame(height: 330)
        .shadow(color: themeLTR.colorLTR(.ltrActionGreen, schemeLTRValue: colorSchemeLTR).opacity(0.22), radius: 26, y: 16)
    }

    private func cornerMarkLTR() -> some View {
        Path { pathLTR in
            pathLTR.move(to: CGPoint(x: 0, y: 18))
            pathLTR.addLine(to: CGPoint(x: 0, y: 0))
            pathLTR.addLine(to: CGPoint(x: 18, y: 0))
        }
        .stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        .frame(width: 18, height: 18)
        .padding(10)
    }
}
