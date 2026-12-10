import Foundation

struct NewsChannel: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let isGoogleNews: Bool
    let languageCode: String

    var initials: String {
        let words = name.split(separator: " ")
        let letters = words.prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }
}

struct NewsArticle: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let translatedTitle: String
    let summary: String
    let translatedSummary: String
    let source: String
    let sourceID: String
    let publishedAt: Date
    let body: String
    let translatedBody: String
    let imageSymbol: String
    let gradientStart: String
    let gradientEnd: String
}

enum NewsSeed {
    static let channels: [NewsChannel] = [
        NewsChannel(id: "al-jazeera-english", name: "Al Jazeera English", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "associated-press", name: "Associated Press", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "australian-financial-review", name: "Australian Financial Review", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "blasting-news-br", name: "Blasting News (BR)", isGoogleNews: false, languageCode: "pt"),
        NewsChannel(id: "business-insider", name: "Business Insider", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "business-insider-uk", name: "Business Insider (UK)", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "crypto-coins-news", name: "Crypto Coins News", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "der-tagesspiegel", name: "Der Tagesspiegel", isGoogleNews: false, languageCode: "de"),
        NewsChannel(id: "entertainment-weekly", name: "Entertainment Weekly", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "goteborgs-posten", name: "Göteborgs-Posten", isGoogleNews: false, languageCode: "sv"),
        NewsChannel(id: "medical-news-today", name: "Medical News Today", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "national-geographic", name: "National Geographic", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "new-york-magazine", name: "New York Magazine", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "svenska-dagbladet", name: "Svenska Dagbladet", isGoogleNews: false, languageCode: "sv"),
        NewsChannel(id: "the-american-conservative", name: "The American Conservative", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-globe-and-mail", name: "The Globe And Mail", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-huffington-post", name: "The Huffington Post", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-jerusalem-post", name: "The Jerusalem Post", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-times-of-india", name: "The Times of India", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-wall-street-journal", name: "The Wall Street Journal", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-washington-post", name: "The Washington Post", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "the-washington-times", name: "The Washington Times", isGoogleNews: false, languageCode: "en"),
        NewsChannel(id: "wirtschafts-woche", name: "Wirtschafts Woche", isGoogleNews: false, languageCode: "de"),
        NewsChannel(id: "google-news-ar", name: "Google News (Argentina)", isGoogleNews: true, languageCode: "es"),
        NewsChannel(id: "google-news-au", name: "Google News (Australia)", isGoogleNews: true, languageCode: "en"),
        NewsChannel(id: "google-news-br", name: "Google News (Brasil)", isGoogleNews: true, languageCode: "pt"),
        NewsChannel(id: "google-news-ca", name: "Google News (Canada)", isGoogleNews: true, languageCode: "en"),
        NewsChannel(id: "google-news-fr", name: "Google News (France)", isGoogleNews: true, languageCode: "fr"),
        NewsChannel(id: "google-news-in", name: "Google News (India)", isGoogleNews: true, languageCode: "en"),
        NewsChannel(id: "google-news-il", name: "Google News (Israel)", isGoogleNews: true, languageCode: "he"),
        NewsChannel(id: "google-news-it", name: "Google News (Italy)", isGoogleNews: true, languageCode: "it"),
        NewsChannel(id: "google-news-ru", name: "Google News (Russia)", isGoogleNews: true, languageCode: "ru"),
        NewsChannel(id: "google-news-sa", name: "Google News (Saudi Arabia)", isGoogleNews: true, languageCode: "ar"),
        NewsChannel(id: "google-news-uk", name: "Google News (UK)", isGoogleNews: true, languageCode: "en")
    ]

    static let articles: [NewsArticle] = [
        NewsArticle(
            id: "n1",
            title: "Cities experiment with car-free weekends to cut pollution",
            translatedTitle: "多座城市试行周末无车日以减少污染",
            summary: "From Madrid to Seoul, city planners are closing central streets to cars on weekends and measuring the impact on air quality.",
            translatedSummary: "从马德里到首尔，城市规划者正在周末关闭市中心街道，并评估其对空气质量的影响。",
            source: "Associated Press",
            sourceID: "associated-press",
            publishedAt: Date().addingTimeInterval(-3600 * 3),
            body: """
            City governments around the world are expanding car-free zones on weekends, hoping to reduce air pollution and give residents more space to walk and cycle.

            In Madrid, several central streets are now closed to private vehicles every Sunday. Early data suggests nitrogen dioxide levels dropped by nearly a fifth on those days. Seoul has taken a similar approach along the Cheonggyecheon stream, where pedestrians replace traffic for two days each month.

            Researchers caution that the long-term benefits depend on whether public transport can absorb the extra demand. "Closing a street is easy; changing how people move is harder," one urban planner said.
            """,
            translatedBody: """
            世界多座城市正在扩大周末无车区域，希望减少空气污染，并给居民更多步行和骑行的空间。

            在马德里，多条市中心街道现在每周日对私家车关闭。早期数据显示，这些日子的二氧化氮水平下降了近五分之一。首尔在清溪川沿岸采取了类似做法，每月有两天由行人取代车流。

            研究人员提醒，长期效果取决于公共交通能否承接额外需求。一位城市规划师表示：“关闭一条街很容易，改变人们的出行方式要难得多。”
            """,
            imageSymbol: "building.2.crop.circle",
            gradientStart: "3A7BD5",
            gradientEnd: "00D2FF"
        ),
        NewsArticle(
            id: "n2",
            title: "Researchers map a faster route to language learning",
            translatedTitle: "研究者绘制出更快的语言学习路径",
            summary: "A new study suggests short, daily conversation practice beats long study sessions for adult learners.",
            translatedSummary: "一项新研究显示，对成年学习者而言，每天简短的口语练习比长时间学习更有效。",
            source: "Medical News Today",
            sourceID: "medical-news-today",
            publishedAt: Date().addingTimeInterval(-3600 * 7),
            body: """
            Adults learning a new language may benefit more from short daily conversations than from weekend study marathons, according to a study published this week.

            Participants who practised speaking for 15 minutes a day showed stronger recall after three months than those who studied for two hours once a week. The researchers say the result points to the importance of spaced repetition and low-pressure speaking.

            The team also found that learners who used translation tools to check their understanding retained more vocabulary, as long as they tried to produce sentences themselves first.
            """,
            translatedBody: """
            本周发表的一项研究显示，成年人学习新语言时，每天简短的口语交流可能比周末突击学习更有益。

            每天练习口语 15 分钟的参与者，在三个月后的记忆表现优于每周学习两小时的人。研究者认为，这说明间隔重复和低压力的口语练习很重要。

            研究团队还发现，使用翻译工具核对理解的学习者能记住更多词汇——前提是他们先尝试自己造句。
            """,
            imageSymbol: "brain.head.profile",
            gradientStart: "7B4397",
            gradientEnd: "DC2430"
        ),
        NewsArticle(
            id: "n3",
            title: "A quieter season for global travel",
            translatedTitle: "全球旅行迎来更安静的一季",
            summary: "Travelers are choosing longer stays and smaller destinations, according to new booking data.",
            translatedSummary: "最新预订数据显示，旅行者正选择更长的停留时间和更小的目的地。",
            source: "Business Insider",
            sourceID: "business-insider",
            publishedAt: Date().addingTimeInterval(-3600 * 12),
            body: """
            Booking platforms report a shift toward longer stays in smaller cities this season, as travelers look for quieter experiences and better value.

            Coastal towns in Portugal and mountain villages in Japan are among the fastest-growing destinations. Operators say visitors are staying an average of two nights longer than last year.

            The trend is not without challenges. Local services in smaller destinations are under pressure, and some communities are introducing limits on short-term rentals.
            """,
            translatedBody: """
            预订平台报告称，本季旅行者更倾向于在小城市停留更久，寻找更安静的体验和更好的性价比。

            葡萄牙的海滨小镇和日本的山村是增长最快的目的地之一。运营者表示，游客的平均停留时间比去年多了两晚。

            这一趋势也带来挑战。小目的地的本地服务承受压力，一些社区开始限制短租。
            """,
            imageSymbol: "airplane.circle.fill",
            gradientStart: "FF8D28",
            gradientEnd: "FFCC00"
        ),
        NewsArticle(
            id: "n4",
            title: "The case for reading news in two languages",
            translatedTitle: "用两种语言读新闻的理由",
            summary: "Language learners and busy readers are using bilingual news feeds to stay informed and improve comprehension.",
            translatedSummary: "语言学习者和忙碌的读者正在使用双语新闻流获取信息并提升理解能力。",
            source: "The Washington Post",
            sourceID: "the-washington-post",
            publishedAt: Date().addingTimeInterval(-3600 * 20),
            body: """
            For readers who want to keep up with the world while learning a language, bilingual news feeds are becoming a practical habit.

            The approach is simple: read a headline in a second language, check the translated summary, then return to the original article. Over time, readers report faster comprehension and a wider vocabulary.

            Educators say the method works best when readers choose topics they already care about, rather than forcing themselves through dry material.
            """,
            translatedBody: """
            对于希望一边了解世界、一边学习语言的读者来说，双语新闻流正在成为一种实用的习惯。

            方法很简单：先用第二语言读标题，查看翻译摘要，再回到原文。坚持一段时间后，读者普遍反馈理解速度更快、词汇量更广。

            教育工作者表示，这种方法最有效的方式是选择自己真正关心的话题，而不是强迫自己阅读枯燥材料。
            """,
            imageSymbol: "newspaper.circle.fill",
            gradientStart: "1D976C",
            gradientEnd: "93F9B9"
        ),
        NewsArticle(
            id: "n5",
            title: "Why small museums are having a moment",
            translatedTitle: "小型博物馆为何正受到关注",
            summary: "Visitors are seeking out local collections and personal stories over crowded flagship institutions.",
            translatedSummary: "相比拥挤的旗舰展馆，游客更青睐本地收藏和个人故事。",
            source: "National Geographic",
            sourceID: "national-geographic",
            publishedAt: Date().addingTimeInterval(-3600 * 26),
            body: """
            Small museums are reporting record interest as travelers look for slower, more personal cultural experiences.

            Curators say the appeal lies in scale: a single room can tell a story without overwhelming the visitor. Many small institutions are also experimenting with multilingual guides and audio tours.

            The challenge is funding. Several museums rely on volunteers and local grants, and some are turning to digital memberships to stay open.
            """,
            translatedBody: """
            随着旅行者寻找更慢、更个人化的文化体验，小型博物馆的关注度正创下新高。

            策展人表示，吸引力来自规模：一个展厅就能讲完一个故事，不会让参观者感到负担。许多小型机构还在尝试多语言导览和语音讲解。

            挑战在于资金。一些博物馆依赖志愿者和本地资助，另一些则转向数字会员制以维持运营。
            """,
            imageSymbol: "building.columns.fill",
            gradientStart: "8E2DE2",
            gradientEnd: "4A00E0"
        ),
        NewsArticle(
            id: "n6",
            title: "A guide to tipping in a changing travel economy",
            translatedTitle: "变化中的旅行经济：小费指南",
            summary: "Tipping norms vary widely, and digital payment screens are making the question more visible.",
            translatedSummary: "小费习惯差异很大，数字支付界面让这一问题更加显眼。",
            source: "The Globe And Mail",
            sourceID: "the-globe-and-mail",
            publishedAt: Date().addingTimeInterval(-3600 * 31),
            body: """
            Tipping customs differ sharply from country to country, and travelers increasingly encounter digital payment screens that ask for a percentage before service is complete.

            In some places, service is included and an extra tip is optional. In others, staff depend on tips. Guides recommend checking local norms before you travel and carrying a little cash.

            The most reliable rule, several hospitality workers said, is simple: ask. A polite question is rarely unwelcome.
            """,
            translatedBody: """
            各国的小费习惯差别很大，旅行者越来越多地遇到在服务完成前就要求选择比例的电子支付界面。

            在一些地方，服务费已包含在账单中，额外小费可选；在另一些地方，员工收入依赖小费。向导建议出行前了解当地习惯，并随身带一点现金。

            多位服务业从业者表示，最可靠的规则很简单：开口问。礼貌的询问通常不会被拒绝。
            """,
            imageSymbol: "creditcard.circle.fill",
            gradientStart: "F2994A",
            gradientEnd: "F2C94C"
        ),
        NewsArticle(
            id: "n7",
            title: "How a simple notebook improved my language practice",
            translatedTitle: "一个简单的笔记本如何改善我的语言练习",
            summary: "A writer describes using a pocket notebook to capture phrases, mistakes and small wins.",
            translatedSummary: "一位作者讲述如何用口袋笔记本记录短语、错误和小进步。",
            source: "The Huffington Post",
            sourceID: "the-huffington-post",
            publishedAt: Date().addingTimeInterval(-3600 * 40),
            body: """
            Language practice does not have to be complicated. For one writer, a small notebook became the most useful tool in a year of study.

            Each day, she wrote down three phrases she heard in context, one mistake she made, and one moment when speaking felt easier. Reviewing the pages weekly revealed patterns she had not noticed.

            The notebook also became a record of progress. "On difficult days, it helped to see how much I had already learned," she wrote.
            """,
            translatedBody: """
            语言练习不必复杂。对一位作者来说，一个小笔记本成了一年学习中最有用的工具。

            每天，她记下在语境中听到的三个短语、自己犯的一个错误，以及一个口语变得更轻松的时刻。每周回顾这些页面，她发现了此前没注意到的规律。

            笔记本也成了进步记录。她写道：“在困难的日子里，看到自己已经学会了这么多，会很有帮助。”
            """,
            imageSymbol: "book.closed.circle.fill",
            gradientStart: "00B4DB",
            gradientEnd: "0083B0"
        ),
        NewsArticle(
            id: "n8",
            title: "Airports add quieter spaces for connecting passengers",
            translatedTitle: "机场为转机旅客增设安静空间",
            summary: "New lounges and rest zones aim to make long layovers less stressful.",
            translatedSummary: "新的休息室和休息区旨在让长时间转机更轻松。",
            source: "Australian Financial Review",
            sourceID: "australian-financial-review",
            publishedAt: Date().addingTimeInterval(-3600 * 50),
            body: """
            Airports are investing in quieter spaces for passengers facing long layovers, from bookable sleep pods to wellness rooms with natural light.

            The changes reflect a broader shift in airport design, where the goal is no longer only to move people efficiently but to make waiting less stressful.

            Some airports are also adding multilingual signage and translation kiosks, recognizing that international connections can be confusing even for experienced travelers.
            """,
            translatedBody: """
            机场正在为长时间转机的旅客投资更安静的空间，从可预订的睡眠舱到带自然光的健康休息室。

            这些变化反映了机场设计更广泛的转变：目标不再只是高效运送旅客，而是让等待的过程更轻松。

            一些机场还在增加多语言标识和翻译服务台，因为即使是经验丰富的旅行者，国际转机也可能令人困惑。
            """,
            imageSymbol: "airplane.departure",
            gradientStart: "00C6FF",
            gradientEnd: "0072FF"
        ),
        NewsArticle(
            id: "n9",
            title: "The unexpected joy of eating where locals eat",
            translatedTitle: "在本地人吃饭的地方用餐，会有意外的快乐",
            summary: "Small neighborhood restaurants are often the best introduction to a city, writers say.",
            translatedSummary: "作家们说，社区小餐馆往往是了解一座城市的最佳入口。",
            source: "The Times of India",
            sourceID: "the-times-of-india",
            publishedAt: Date().addingTimeInterval(-3600 * 60),
            body: """
            Travelers searching for authentic experiences often overlook the simplest option: the neighborhood restaurant around the corner.

            These places tend to have short menus, steady regulars and prices that make daily eating possible. Language barriers are part of the experience, and a translation app can help bridge the gap.

            Several chefs said visitors should ask what is fresh that day. The answer is usually the best thing on the menu.
            """,
            translatedBody: """
            寻找真实体验的旅行者常常忽略最简单的选择：街角的社区餐馆。

            这些地方通常菜单不长，有稳定的常客，价格也足以支撑日常用餐。语言障碍是体验的一部分，翻译应用可以帮助弥合差距。

            几位厨师表示，游客应该问问当天什么食材新鲜。答案通常就是菜单上最好吃的东西。
            """,
            imageSymbol: "fork.knife.circle.fill",
            gradientStart: "EB3349",
            gradientEnd: "F45C43"
        ),
        NewsArticle(
            id: "n10",
            title: "Five phrases that make travel easier",
            translatedTitle: "让旅行更轻松的五句话",
            summary: "A short list of polite, practical expressions that work in almost any destination.",
            translatedSummary: "一份简短清单，列出几乎在任何目的地都适用的礼貌实用表达。",
            source: "Al Jazeera English",
            sourceID: "al-jazeera-english",
            publishedAt: Date().addingTimeInterval(-3600 * 70),
            body: """
            Travelers do not need fluency to communicate well. A handful of phrases, practiced until they feel natural, can carry most everyday encounters.

            Greetings, a polite request for help, a question about prices and a sincere thank-you cover a surprising range of situations. Saying them slowly and with a smile matters more than perfect grammar.

            Local people often respond warmly to the effort, even when the accent is far from perfect.
            """,
            translatedBody: """
            旅行者不需要流利，也能很好地沟通。几句练到自然的表达，足以应对大多数日常场景。

            问候、礼貌求助、询问价格和真诚道谢，能覆盖惊人地多的情境。慢慢说、带着微笑，比完美的语法更重要。

            即使口音并不标准，本地人通常也会热情回应这份努力。
            """,
            imageSymbol: "quote.bubble.fill",
            gradientStart: "11998E",
            gradientEnd: "38EF7D"
        ),
        NewsArticle(
            id: "n11",
            title: "Mountain towns prepare for a longer hiking season",
            translatedTitle: "山区小镇为更长的徒步季做准备",
            summary: "Warm weather is extending the hiking season, bringing both opportunity and strain.",
            translatedSummary: "温暖的天气延长了徒步季，既带来机会也带来压力。",
            source: "Der Tagesspiegel",
            sourceID: "der-tagesspiegel",
            publishedAt: Date().addingTimeInterval(-3600 * 80),
            body: """
            Mountain communities are adjusting to a longer hiking season as mild weather extends into autumn.

            Businesses welcome the additional visitors, but rescue services and trail maintenance teams are stretched. Local officials are asking hikers to plan carefully and carry enough water.

            Some towns are investing in multilingual trail signs and digital maps, making routes easier to follow for international visitors.
            """,
            translatedBody: """
            随着温和天气延续到秋季，山区社区正在适应更长的徒步季。

            商家欢迎更多游客，但救援服务和步道维护团队面临压力。当地官员呼吁徒步者仔细规划并携带足够饮水。

            一些小镇正在投资多语言步道标识和数字地图，让国际游客更容易识别路线。
            """,
            imageSymbol: "mountain.2.fill",
            gradientStart: "5A3F37",
            gradientEnd: "2C7744"
        ),
        NewsArticle(
            id: "n12",
            title: "Why your phone's offline features matter more than ever",
            translatedTitle: "为什么手机的离线功能比以往更重要",
            summary: "Offline maps, language packs and translation tools are becoming essential travel companions.",
            translatedSummary: "离线地图、语言包和翻译工具正成为必不可少的旅行伙伴。",
            source: "The Wall Street Journal",
            sourceID: "the-wall-street-journal",
            publishedAt: Date().addingTimeInterval(-3600 * 90),
            body: """
            Travelers increasingly rely on offline features that keep working when the network does not.

            Offline maps and translation packs take up storage but can be invaluable on long flights, in remote areas or when roaming charges loom. Device makers are responding with smaller models and better on-device processing.

            Security experts recommend downloading what you need before departure, and testing it once while still connected.
            """,
            translatedBody: """
            旅行者越来越依赖在网络不可用时仍能工作的离线功能。

            离线地图和翻译包会占用存储空间，但在长途航班、偏远地区或面临漫游费用时非常宝贵。设备厂商正以更小的模型和更好的端上处理能力回应这一需求。

            安全专家建议在出发前下载所需内容，并在仍有网络时测试一次。
            """,
            imageSymbol: "wifi.slash.circle.fill",
            gradientStart: "232526",
            gradientEnd: "414345"
        )
    ]
}
