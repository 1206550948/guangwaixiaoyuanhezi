import Foundation

// 由《新生代英语（第二版）》基础教程 1 / 2 配套课件中的 Words & Expressions 整理生成。
// 每册 8 个单元，可在单词练习中自由选择书本与单元。

struct WordUnit: Identifiable, Hashable {
    let id: String
    let title: String
    let words: [WordItem]
}

struct WordBook: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let units: [WordUnit]
}

enum WordLibrary {
    static let books: [WordBook] = [
        WordBook(
            id: "base1",
            title: "新生代英语基础教程 1",
            subtitle: "第二版 · 基础篇",
            units: [
                WordUnit(
                    id: "base1-unit-1",
                    title: "Unit 1",
                    words: base1Unit1
                ),
                WordUnit(
                    id: "base1-unit-2",
                    title: "Unit 2",
                    words: base1Unit2
                ),
                WordUnit(
                    id: "base1-unit-3",
                    title: "Unit 3",
                    words: base1Unit3
                ),
                WordUnit(
                    id: "base1-unit-4",
                    title: "Unit 4",
                    words: base1Unit4
                ),
                WordUnit(
                    id: "base1-unit-5",
                    title: "Unit 5",
                    words: base1Unit5
                ),
                WordUnit(
                    id: "base1-unit-6",
                    title: "Unit 6",
                    words: base1Unit6
                ),
                WordUnit(
                    id: "base1-unit-7",
                    title: "Unit 7",
                    words: base1Unit7
                ),
                WordUnit(
                    id: "base1-unit-8",
                    title: "Unit 8",
                    words: base1Unit8
                ),
            ]
        ),
        WordBook(
            id: "base2",
            title: "新生代英语基础教程 2",
            subtitle: "第二版 · 基础篇",
            units: [
                WordUnit(
                    id: "base2-unit-1",
                    title: "Unit 1",
                    words: base2Unit1
                ),
                WordUnit(
                    id: "base2-unit-2",
                    title: "Unit 2",
                    words: base2Unit2
                ),
                WordUnit(
                    id: "base2-unit-3",
                    title: "Unit 3",
                    words: base2Unit3
                ),
                WordUnit(
                    id: "base2-unit-4",
                    title: "Unit 4",
                    words: base2Unit4
                ),
                WordUnit(
                    id: "base2-unit-5",
                    title: "Unit 5",
                    words: base2Unit5
                ),
                WordUnit(
                    id: "base2-unit-6",
                    title: "Unit 6",
                    words: base2Unit6
                ),
                WordUnit(
                    id: "base2-unit-7",
                    title: "Unit 7",
                    words: base2Unit7
                ),
                WordUnit(
                    id: "base2-unit-8",
                    title: "Unit 8",
                    words: base2Unit8
                ),
            ]
        ),
    ]

    private static let base1Unit1: [WordItem] = [
        WordItem(
            english: "coke",
            chinese: "可口可乐",
            acceptedChinese: ["可口可乐"],
            acceptedEnglish: ["coke"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Would you like some ice in your coke?",
            translation: "你的可乐中要放些冰块吗？"
        ),
        WordItem(
            english: "diner",
            chinese: "小餐馆；小饭店",
            acceptedChinese: ["小餐馆；小饭店", "小餐馆", "小饭店"],
            acceptedEnglish: ["diner"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We had a meal in a diner.",
            translation: "我们在一家小餐馆吃了顿饭。"
        ),
        WordItem(
            english: "engineer",
            chinese: "工程师",
            acceptedChinese: ["工程师"],
            acceptedEnglish: ["engineer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is a famous engineer.",
            translation: "他是一位著名的工程师。"
        ),
        WordItem(
            english: "familiar",
            chinese: "熟悉的",
            acceptedChinese: ["熟悉的"],
            acceptedEnglish: ["familiar"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The boys are familiar with each other.",
            translation: "男孩们彼此很熟悉。"
        ),
        WordItem(
            english: "hamburger",
            chinese: "汉堡包",
            acceptedChinese: ["汉堡包"],
            acceptedEnglish: ["hamburger"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She ate two hamburgers.",
            translation: "她吃了两个汉堡包。"
        ),
        WordItem(
            english: "instructor",
            chinese: "教练；大学讲师",
            acceptedChinese: ["教练；大学讲师", "教练", "大学讲师"],
            acceptedEnglish: ["instructor"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My father is a football instructor.",
            translation: "我父亲是一名足球教练。"
        ),
        WordItem(
            english: "Ireland",
            chinese: "爱尔兰",
            acceptedChinese: ["爱尔兰"],
            acceptedEnglish: ["ireland"],
            phonetic: "",
            partOfSpeech: "",
            example: "Tom lives in Ireland.",
            translation: "汤姆住在爱尔兰。"
        ),
        WordItem(
            english: "Japan",
            chinese: "日本",
            acceptedChinese: ["日本"],
            acceptedEnglish: ["japan"],
            phonetic: "",
            partOfSpeech: "",
            example: "My teacher is from Japan.",
            translation: "我的老师来自日本。"
        ),
        WordItem(
            english: "waitress",
            chinese: "女服务员",
            acceptedChinese: ["女服务员"],
            acceptedEnglish: ["waitress"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I will ask the waitress for the bill.",
            translation: "我要让女服务员把账单拿来。"
        ),
        WordItem(
            english: "chill",
            chinese: "放松；冷静",
            acceptedChinese: ["放松；冷静", "放松", "冷静"],
            acceptedEnglish: ["chill"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "We went home and chilled in front of the TV.",
            translation: "我们回到家，看电视放松一下。"
        ),
        WordItem(
            english: "married",
            chinese: "已婚的",
            acceptedChinese: ["已婚的"],
            acceptedEnglish: ["married"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Is he married?",
            translation: "他结婚了吗？"
        ),
        WordItem(
            english: "math",
            chinese: "数学",
            acceptedChinese: ["数学"],
            acceptedEnglish: ["math"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Tom is good at math.",
            translation: "汤姆擅长数学。"
        ),
        WordItem(
            english: "move",
            chinese: "搬家；移动",
            acceptedChinese: ["搬家；移动", "搬家", "移动"],
            acceptedEnglish: ["move"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What’s the date of your move?",
            translation: "你什么时候搬家？"
        ),
        WordItem(
            english: "semester",
            chinese: "一学期；半学年",
            acceptedChinese: ["一学期；半学年", "一学期", "半学年"],
            acceptedEnglish: ["semester"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "In the first semester, you will take three subjects.",
            translation: "你在第一学期要选三门课。"
        ),
        WordItem(
            english: "at one’s service",
            chinese: "听候吩咐；乐意效劳",
            acceptedChinese: ["听候吩咐；乐意效劳", "听候吩咐", "乐意效劳"],
            acceptedEnglish: ["at one’s service", "at one's service"],
            phonetic: "",
            partOfSpeech: "",
            example: "If you need any help, I’m at your service.",
            translation: "如果你需要什么帮助的话，我乐意为你效劳。"
        ),
        WordItem(
            english: "look forward to",
            chinese: "期望；期待",
            acceptedChinese: ["期望；期待", "期望", "期待"],
            acceptedEnglish: ["look forward to"],
            phonetic: "",
            partOfSpeech: "",
            example: "I am looking forward to seeing you.",
            translation: "我期待见到你。"
        ),
        WordItem(
            english: "not yet",
            chinese: "还没有",
            acceptedChinese: ["还没有"],
            acceptedEnglish: ["not yet"],
            phonetic: "",
            partOfSpeech: "",
            example: "A: Has he come?",
            translation: "他来了吗？ B: Not yet.               还没有。"
        ),
        WordItem(
            english: "company",
            chinese: "公司",
            acceptedChinese: ["公司"],
            acceptedEnglish: ["company"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It is the largest computer company in the world.",
            translation: "这是全球最大的计算机公司。"
        ),
        WordItem(
            english: "interview",
            chinese: "面试；采访",
            acceptedChinese: ["面试；采访", "面试", "采访"],
            acceptedEnglish: ["interview"],
            phonetic: "",
            partOfSpeech: "v. & n.",
            example: "He has an interview next week.",
            translation: "他下周有一个面试。"
        ),
        WordItem(
            english: "interviewee",
            chinese: "参加面试者；被采访者",
            acceptedChinese: ["参加面试者；被采访者", "参加面试者", "被采访者"],
            acceptedEnglish: ["interviewee"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This interviewee was asked many questions.",
            translation: "这位面试者被问了许多问题。"
        ),
        WordItem(
            english: "platform",
            chinese: "月台；站台",
            acceptedChinese: ["月台；站台", "月台", "站台"],
            acceptedEnglish: ["platform"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The train will depart from Platform 6.",
            translation: "这辆火车将从六号站台开出。"
        ),
        WordItem(
            english: "push",
            chinese: "推；推开",
            acceptedChinese: ["推；推开", "推", "推开"],
            acceptedEnglish: ["push"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "We pushed the piano but it didn’t move.",
            translation: "我们使劲推钢琴，但它一动不动。"
        ),
        WordItem(
            english: "seat",
            chinese: "座位",
            acceptedChinese: ["座位"],
            acceptedEnglish: ["seat"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She sat in her seat.",
            translation: "她坐在自己的座位上。"
        ),
        WordItem(
            english: "station",
            chinese: "车站",
            acceptedChinese: ["车站"],
            acceptedEnglish: ["station"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Is there a waiting room in the station？",
            translation: "车站里有候车室吗？"
        ),
        WordItem(
            english: "in a hurry",
            chinese: "匆忙；急忙",
            acceptedChinese: ["匆忙；急忙", "匆忙", "急忙"],
            acceptedEnglish: ["in a hurry"],
            phonetic: "",
            partOfSpeech: "",
            example: "He had to leave in a hurry.",
            translation: "他不得不赶快离开了。"
        ),
        WordItem(
            english: "push past sb.",
            chinese: "从某人身边挤过去",
            acceptedChinese: ["从某人身边挤过去"],
            acceptedEnglish: ["push past sb.", "push past sb"],
            phonetic: "",
            partOfSpeech: "",
            example: "She pushed past him and went to the door.",
            translation: "她从他身边挤过去，走向门口。"
        ),
        WordItem(
            english: "So what?",
            chinese: "那又怎样？",
            acceptedChinese: ["那又怎样？"],
            acceptedEnglish: ["so what?"],
            phonetic: "",
            partOfSpeech: "",
            example: "A: He doesn’t like you.",
            translation: "他不喜欢你。 B: So what?                      那又怎样？"
        ),
    ]

    private static let base1Unit2: [WordItem] = [
        WordItem(
            english: "cancel",
            chinese: "取消；撤销",
            acceptedChinese: ["取消；撤销", "取消", "撤销"],
            acceptedEnglish: ["cancel"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "All fights have been canceled because of bad weather.",
            translation: "因天气恶劣，所有航班均被取消。 I have to cancel our meeting tomorrow. 我得取消我们明天的会议。"
        ),
        WordItem(
            english: "poncho",
            chinese: "披风；斗篷",
            acceptedChinese: ["披风；斗篷", "披风", "斗篷"],
            acceptedEnglish: ["poncho"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Tom bought a waterproof poncho.",
            translation: "汤姆买了件防雨披风。"
        ),
        WordItem(
            english: "rainy",
            chinese: "多雨的",
            acceptedChinese: ["多雨的"],
            acceptedEnglish: ["rainy"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I hate rainy weather.",
            translation: "我讨厌雨天。"
        ),
        WordItem(
            english: "storm",
            chinese: "暴风雨",
            acceptedChinese: ["暴风雨"],
            acceptedEnglish: ["storm"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The storm broke at five o’clock.",
            translation: "五点钟时，暴风雨突然来袭。"
        ),
        WordItem(
            english: "sunny",
            chinese: "阳光充足的",
            acceptedChinese: ["阳光充足的"],
            acceptedEnglish: ["sunny"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It was a sunny day.",
            translation: "那是一个阳光明媚的日子。"
        ),
        WordItem(
            english: "umbrella",
            chinese: "雨伞；遮阳伞",
            acceptedChinese: ["雨伞；遮阳伞", "雨伞", "遮阳伞"],
            acceptedEnglish: ["umbrella"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I put up my umbrella.",
            translation: "我撑开了伞。"
        ),
        WordItem(
            english: "windy",
            chinese: "风大的；多风的",
            acceptedChinese: ["风大的；多风的", "风大的", "多风的"],
            acceptedEnglish: ["windy"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It’s rather windy today.",
            translation: "今天风很大。"
        ),
        WordItem(
            english: "FM",
            chinese: "调频",
            acceptedChinese: ["调频"],
            acceptedEnglish: ["fm"],
            phonetic: "",
            partOfSpeech: "",
            example: "I can get lots of FM stations on this radio.",
            translation: "用这台收音机我能收到许多调频电台。"
        ),
        WordItem(
            english: "radio station",
            chinese: "广播电台",
            acceptedChinese: ["广播电台"],
            acceptedEnglish: ["radio station"],
            phonetic: "",
            partOfSpeech: "",
            example: "This radio station recently pumps out pop music.",
            translation: "这家广播电台近来连续播放流行音乐。"
        ),
        WordItem(
            english: "weather forecast",
            chinese: "天气预报",
            acceptedChinese: ["天气预报"],
            acceptedEnglish: ["weather forecast"],
            phonetic: "",
            partOfSpeech: "",
            example: "Sometimes the weather forecast is accurate, sometimes not.",
            translation: "天气预报有时准，有时不准。"
        ),
        WordItem(
            english: "blow",
            chinese: "风吹；刮风",
            acceptedChinese: ["风吹；刮风", "风吹", "刮风"],
            acceptedEnglish: ["blow"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "It was blowing hard.",
            translation: "风刮得厉害。"
        ),
        WordItem(
            english: "except",
            chinese: "除……之外",
            acceptedChinese: ["除……之外"],
            acceptedEnglish: ["except"],
            phonetic: "",
            partOfSpeech: "prep.",
            example: "We work every day except Sunday.",
            translation: "我们除星期天外每天都工作。 They all came except Matt. 除马特外他们都来了。"
        ),
        WordItem(
            english: "gosh int.",
            chinese: "啊呀；天啊（表示惊讶）",
            acceptedChinese: ["啊呀；天啊", "啊呀", "天啊", "啊呀；天啊（表示惊讶）"],
            acceptedEnglish: ["gosh int.", "gosh int"],
            phonetic: "",
            partOfSpeech: "",
            example: "Gosh, it’s cold out today.",
            translation: "天哪，今天外面好冷。 Gosh, is that the time? 啊呀，都这会儿啦？"
        ),
        WordItem(
            english: "set",
            chinese: "（起跑前）就位",
            acceptedChinese: ["就位", "（起跑前）就位"],
            acceptedEnglish: ["set"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "They have set themselves for this competition.",
            translation: "他们已经各就各位。"
        ),
        WordItem(
            english: "shoot int.",
            chinese: "糟糕；倒霉（用于表示懊恼或失望）",
            acceptedChinese: ["糟糕；倒霉", "糟糕", "倒霉", "糟糕；倒霉（用于表示懊恼或失望）"],
            acceptedEnglish: ["shoot int.", "shoot int"],
            phonetic: "",
            partOfSpeech: "",
            example: "Shoot! I’ve forgotten my book.",
            translation: "倒霉，我忘了带书。 Shoot! I forget to buy milk. 倒霉，我忘了买牛奶。"
        ),
        WordItem(
            english: "thunder",
            chinese: "雷声",
            acceptedChinese: ["雷声"],
            acceptedEnglish: ["thunder"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There’s thunder in the air.",
            translation: "打雷了。"
        ),
        WordItem(
            english: "wet",
            chinese: "潮湿的；多雨的",
            acceptedChinese: ["潮湿的；多雨的", "潮湿的", "多雨的"],
            acceptedEnglish: ["wet"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I’ve washed your shirt but it’s still wet.",
            translation: "我洗了你的衬衫，不过现在还是湿的。"
        ),
        WordItem(
            english: "whew int.",
            chinese: "哟；哎呀（表示惊讶、厌恶等）",
            acceptedChinese: ["哟；哎呀", "哟", "哎呀", "哟；哎呀（表示惊讶、厌恶等）"],
            acceptedEnglish: ["whew int.", "whew int"],
            phonetic: "",
            partOfSpeech: "",
            example: "Ten grand? Whew!",
            translation: "一万英镑? 哟！ Whew, it was hot. 哟, 太热了。"
        ),
        WordItem(
            english: "wreck",
            chinese: "毁坏；损坏",
            acceptedChinese: ["毁坏；损坏", "毁坏", "损坏"],
            acceptedEnglish: ["wreck"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The building had been wrecked by the explosion.",
            translation: "这个建筑在这次爆炸中毁于一旦。"
        ),
        WordItem(
            english: "agree with sb.",
            chinese: "同意某人（的意见）",
            acceptedChinese: ["同意某人", "同意某人（的意见）"],
            acceptedEnglish: ["agree with sb.", "agree with sb"],
            phonetic: "",
            partOfSpeech: "",
            example: "I agree with the comments in you email.",
            translation: "我同意你邮件里的话。 Hardly anyone agreed with her. 几乎没有人同意她的意见。"
        ),
        WordItem(
            english: "get worse",
            chinese: "变糟",
            acceptedChinese: ["变糟"],
            acceptedEnglish: ["get worse"],
            phonetic: "",
            partOfSpeech: "",
            example: "His hearing is getting worse.",
            translation: "他的听觉越来越差了。 The patient is getting worse this morning. 今天早晨病人的情况恶化了。"
        ),
        WordItem(
            english: "inside out",
            chinese: "里面朝外；翻面地",
            acceptedChinese: ["里面朝外；翻面地", "里面朝外", "翻面地"],
            acceptedEnglish: ["inside out"],
            phonetic: "",
            partOfSpeech: "",
            example: "Dry the cup inside out with a cloth.",
            translation: "用抹布把杯子里里外外都弄干。 He wore his coat inside out. 他反穿着上衣。"
        ),
        WordItem(
            english: "brightly",
            chinese: "明媚地；灿烂地",
            acceptedChinese: ["明媚地；灿烂地", "明媚地", "灿烂地"],
            acceptedEnglish: ["brightly"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "You should eat more brightly colored fruits and vegetables.",
            translation: "你应该多吃色彩鲜艳的水果和蔬菜。"
        ),
        WordItem(
            english: "Britain",
            chinese: "英国",
            acceptedChinese: ["英国"],
            acceptedEnglish: ["britain"],
            phonetic: "",
            partOfSpeech: "",
            example: "Tom comes from Britain.",
            translation: "汤姆来自英国。"
        ),
        WordItem(
            english: "British",
            chinese: "英国的；英国人的",
            acceptedChinese: ["英国的；英国人的", "英国的", "英国人的"],
            acceptedEnglish: ["british"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He was born in Japan, but his parents are British.",
            translation: "他出生在日本，但父母是英国人。"
        ),
        WordItem(
            english: "ceremony",
            chinese: "典礼；仪式",
            acceptedChinese: ["典礼；仪式", "典礼", "仪式"],
            acceptedEnglish: ["ceremony"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I will attend Tom’s wedding ceremony tomorrow.",
            translation: "我明天要参加汤姆的结婚典礼。"
        ),
        WordItem(
            english: "funny",
            chinese: "有趣的；好笑的",
            acceptedChinese: ["有趣的；好笑的", "有趣的", "好笑的"],
            acceptedEnglish: ["funny"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Do you remember any funny stories about work?",
            translation: "你能想起来工作上的什么趣事吗？ I know he is just being funny. 我知道他只不过在逗乐子。"
        ),
        WordItem(
            english: "official",
            chinese: "官方的，正式的",
            acceptedChinese: ["官方的，正式的", "官方的", "正式的"],
            acceptedEnglish: ["official"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "You will have to get official permission first.",
            translation: "你必须先得到正式的许可。"
        ),
        WordItem(
            english: "spy",
            chinese: "间谍；密探",
            acceptedChinese: ["间谍；密探", "间谍", "密探"],
            acceptedEnglish: ["spy"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He was a foreign spy.",
            translation: "他是个外国间谍。"
        ),
        WordItem(
            english: "terrible",
            chinese: "糟糕的；可怕的",
            acceptedChinese: ["糟糕的；可怕的", "糟糕的", "可怕的"],
            acceptedEnglish: ["terrible"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It was a terrible experience.",
            translation: "这是一次糟糕的经历。 The food was terrible. 食物糟透了。"
        ),
        WordItem(
            english: "usual",
            chinese: "通常的；惯常的",
            acceptedChinese: ["通常的；惯常的", "通常的", "惯常的"],
            acceptedEnglish: ["usual"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He asked some usual questions",
            translation: "他问了一些寻常的问题。 We will meet at the usual time. 我们还是在老时间见面。"
        ),
        WordItem(
            english: "waterproof",
            chinese: "防水的",
            acceptedChinese: ["防水的"],
            acceptedEnglish: ["waterproof"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I need to buy a waterproof clothing.",
            translation: "我需要买一件防水衣。 An umbrella should be waterproof. 雨伞应能防水。"
        ),
        WordItem(
            english: "weapon",
            chinese: "武器；兵器",
            acceptedChinese: ["武器；兵器", "武器", "兵器"],
            acceptedEnglish: ["weapon"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The police are still looking for the murder weapon.",
            translation: "警方还在寻找凶器。"
        ),
        WordItem(
            english: "rain cats and dogs",
            chinese: "倾盆大雨",
            acceptedChinese: ["倾盆大雨"],
            acceptedEnglish: ["rain cats and dogs"],
            phonetic: "",
            partOfSpeech: "",
            example: "It rains cats and dogs.",
            translation: "大雨倾盆。"
        ),
    ]

    private static let base1Unit3: [WordItem] = [
        WordItem(
            english: "delicious",
            chinese: "美味的；可口的",
            acceptedChinese: ["美味的；可口的", "美味的", "可口的"],
            acceptedEnglish: ["delicious"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The beef tastes delicious.",
            translation: "牛肉美味可口。"
        ),
        WordItem(
            english: "dessert",
            chinese: "甜食；甜点",
            acceptedChinese: ["甜食；甜点", "甜食", "甜点"],
            acceptedEnglish: ["dessert"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What’s for dessert?",
            translation: "餐后甜点吃什么？"
        ),
        WordItem(
            english: "pasta",
            chinese: "意大利面食",
            acceptedChinese: ["意大利面食"],
            acceptedEnglish: ["pasta"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The Wuhan people prefer hot dry noodles to pasta for breakfast.",
            translation: "武汉人早餐的时候更喜欢吃热干面，而不是意大利面。"
        ),
        WordItem(
            english: "salad",
            chinese: "色拉",
            acceptedChinese: ["色拉"],
            acceptedEnglish: ["salad"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I am not fond of salad.",
            translation: "我不喜欢吃沙拉。"
        ),
        WordItem(
            english: "soda",
            chinese: "汽水；苏打水",
            acceptedChinese: ["汽水；苏打水", "汽水", "苏打水"],
            acceptedEnglish: ["soda"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He had a soda just now.",
            translation: "他刚刚喝了一瓶汽水。"
        ),
        WordItem(
            english: "sugar",
            chinese: "糖",
            acceptedChinese: ["糖"],
            acceptedEnglish: ["sugar"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "How many sugars do you need in your tea?",
            translation: "你茶里要放几块方糖？"
        ),
        WordItem(
            english: "vegetable",
            chinese: "蔬 菜",
            acceptedChinese: ["蔬 菜"],
            acceptedEnglish: ["vegetable"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The children don’t eat enough vegetables.",
            translation: "孩子们吃的蔬菜不够。"
        ),
        WordItem(
            english: "French fries",
            chinese: "炸马铃薯条",
            acceptedChinese: ["炸马铃薯条"],
            acceptedEnglish: ["french fries"],
            phonetic: "",
            partOfSpeech: "",
            example: "Tom likes French fries.",
            translation: "汤姆喜欢吃炸马铃薯条。"
        ),
        WordItem(
            english: "iced tea",
            chinese: "冰茶",
            acceptedChinese: ["冰茶"],
            acceptedEnglish: ["iced tea"],
            phonetic: "",
            partOfSpeech: "",
            example: "Give me a cup of iced tea.",
            translation: "给我一杯冰茶。"
        ),
        WordItem(
            english: "lose weight",
            chinese: "减肥",
            acceptedChinese: ["减肥"],
            acceptedEnglish: ["lose weight"],
            phonetic: "",
            partOfSpeech: "",
            example: "She is trying to lose weight.",
            translation: "她正在设法减肥。"
        ),
        WordItem(
            english: "cheeseburger",
            chinese: "干酪汉堡包",
            acceptedChinese: ["干酪汉堡包"],
            acceptedEnglish: ["cheeseburger"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I ordered a cheeseburger.",
            translation: "我点了一个干酪汉堡包。"
        ),
        WordItem(
            english: "chip",
            chinese: "（ 常用复数）炸薯片",
            acceptedChinese: ["炸薯片", "（ 常用复数）炸薯片"],
            acceptedEnglish: ["chip"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "All main courses are served with chips.",
            translation: "所有的主菜都配有炸薯片。"
        ),
        WordItem(
            english: "menu",
            chinese: "菜单",
            acceptedChinese: ["菜单"],
            acceptedEnglish: ["menu"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What’s on the menu?",
            translation: "菜单上有什么菜？"
        ),
        WordItem(
            english: "sauce",
            chinese: "酱汁；调味汁",
            acceptedChinese: ["酱汁；调味汁", "酱汁", "调味汁"],
            acceptedEnglish: ["sauce"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I want orange sauce.",
            translation: "我想要橘子酱。"
        ),
        WordItem(
            english: "slice",
            chinese: "薄片；切片 v. 把（食物）切成薄片",
            acceptedChinese: ["薄片；切片 v. 把切成薄片", "薄片", "切片 v. 把切成薄片", "薄片；切片 v. 把（食物）切成薄片"],
            acceptedEnglish: ["slice"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Please cut the bread in thin slices.",
            translation: "请把面包切成薄片。"
        ),
        WordItem(
            english: "special",
            chinese: "特色菜；特价",
            acceptedChinese: ["特色菜；特价", "特色菜", "特价"],
            acceptedEnglish: ["special"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There are daily specials to choose from.",
            translation: "每天有特色菜供选择。"
        ),
        WordItem(
            english: "taco",
            chinese: "墨西哥玉米薄饼卷",
            acceptedChinese: ["墨西哥玉米薄饼卷"],
            acceptedEnglish: ["taco"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My favorite food is taco.",
            translation: "我最爱的食物是墨西哥玉米薄饼卷。"
        ),
        WordItem(
            english: "thirsty",
            chinese: "口渴的",
            acceptedChinese: ["口渴的"],
            acceptedEnglish: ["thirsty"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I am so thirsty and I need water.",
            translation: "我好渴我需要喝水。"
        ),
        WordItem(
            english: "vanilla",
            chinese: "香草味的",
            acceptedChinese: ["香草味的"],
            acceptedEnglish: ["vanilla"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Ann likes vanilla ice cream.",
            translation: "安娜喜欢香草味的冰淇淋。"
        ),
        WordItem(
            english: "a slice of",
            chinese: "一片",
            acceptedChinese: ["一片"],
            acceptedEnglish: ["a slice of"],
            phonetic: "",
            partOfSpeech: "",
            example: "Anna ate a slice of bread and butter for breakfast.",
            translation: "安娜早餐吃了一片涂黄油的面包。"
        ),
        WordItem(
            english: "knock yourself out",
            chinese: "随便；别客气",
            acceptedChinese: ["随便；别客气", "随便", "别客气"],
            acceptedEnglish: ["knock yourself out"],
            phonetic: "",
            partOfSpeech: "",
            example: "—Could you give me your pencil for a while?",
            translation: "能借你的铅笔用一下吗？ —Knock yourself out. My pencil is on the table. 随意，我的铅笔就在桌子上。"
        ),
        WordItem(
            english: "bake",
            chinese: "烤；烘",
            acceptedChinese: ["烤；烘", "烤", "烘"],
            acceptedEnglish: ["bake"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I am baking a cake for my mother.",
            translation: "我在给我妈妈做蛋糕。"
        ),
        WordItem(
            english: "cocoa",
            chinese: "可可粉；可可饮料",
            acceptedChinese: ["可可粉；可可饮料", "可可粉", "可可饮料"],
            acceptedEnglish: ["cocoa"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I want a mug of cocoa.",
            translation: "我要一大杯热可可饮料。"
        ),
        WordItem(
            english: "contain",
            chinese: "包含；含有",
            acceptedChinese: ["包含；含有", "包含", "含有"],
            acceptedEnglish: ["contain"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The can contains milk.",
            translation: "罐里装的是牛奶。 This drink doesn’t contain any alcohol. 这种饮料不含任何酒精。"
        ),
        WordItem(
            english: "ingredient",
            chinese: "（烹调用的）食材",
            acceptedChinese: ["食材", "（烹调用的）食材"],
            acceptedEnglish: ["ingredient"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Combine all the ingredients in a large bowl.",
            translation: "把所有原料都放在一个大碗里。"
        ),
        WordItem(
            english: "luxury",
            chinese: "奢华；奢侈",
            acceptedChinese: ["奢华；奢侈", "奢华", "奢侈"],
            acceptedEnglish: ["luxury"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He stays in a luxury hotel.",
            translation: "他住在一个豪华酒店。"
        ),
        WordItem(
            english: "natural",
            chinese: "天然的；自然的",
            acceptedChinese: ["天然的；自然的", "天然的", "自然的"],
            acceptedEnglish: ["natural"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "All the fibers are natural.",
            translation: "所有这些纤维都是天然的。"
        ),
        WordItem(
            english: "nut",
            chinese: "坚果（仁）",
            acceptedChinese: ["坚果", "坚果（仁）"],
            acceptedEnglish: ["nut"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Please buy some nuts.",
            translation: "请买些坚果。"
        ),
        WordItem(
            english: "oak",
            chinese: "橡木；橡树",
            acceptedChinese: ["橡木；橡树", "橡木", "橡树"],
            acceptedEnglish: ["oak"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Ships used to be made of oak.",
            translation: "以前的船是由橡木制成的。"
        ),
        WordItem(
            english: "organic",
            chinese: "有机的；不使用化肥的",
            acceptedChinese: ["有机的；不使用化肥的", "有机的", "不使用化肥的"],
            acceptedEnglish: ["organic"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I want to buy some organic vegetables.",
            translation: "我想买一些有机蔬菜。"
        ),
        WordItem(
            english: "pesticide",
            chinese: "杀虫剂；农药",
            acceptedChinese: ["杀虫剂；农药", "杀虫剂", "农药"],
            acceptedEnglish: ["pesticide"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We have to use pesticide.",
            translation: "我们需要使用杀虫剂。"
        ),
        WordItem(
            english: "ripen",
            chinese: "（使）成熟",
            acceptedChinese: ["成熟", "（使）成熟"],
            acceptedEnglish: ["ripen"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The grapes has ripened on the vine.",
            translation: "藤上的葡萄熟了。"
        ),
        WordItem(
            english: "salmon",
            chinese: "鲑鱼（肉）；三文鱼（肉）",
            acceptedChinese: ["鲑鱼；三文鱼", "鲑鱼", "三文鱼", "鲑鱼（肉）；三文鱼（肉）"],
            acceptedEnglish: ["salmon"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Tom caught a salmon yesterday.",
            translation: "汤姆昨天抓到了一条鲑鱼。"
        ),
        WordItem(
            english: "smoked",
            chinese: "烟熏的",
            acceptedChinese: ["烟熏的"],
            acceptedEnglish: ["smoked"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He is cooking smoked sausage.",
            translation: "他正在做熏香肠。"
        ),
        WordItem(
            english: "vitamin",
            chinese: "维生素",
            acceptedChinese: ["维生素"],
            acceptedEnglish: ["vitamin"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Vitamin is very important to our health.",
            translation: "维生素对我们的健康很重要。"
        ),
        WordItem(
            english: "baked beans（",
            chinese: "加番茄酱的）烘豆",
            acceptedChinese: ["加番茄酱的）烘豆"],
            acceptedEnglish: ["baked beans（"],
            phonetic: "",
            partOfSpeech: "",
            example: "I ordered baked beans.",
            translation: "我点了烘豆。"
        ),
        WordItem(
            english: "free from",
            chinese: "没有；免于",
            acceptedChinese: ["没有；免于", "没有", "免于"],
            acceptedEnglish: ["free from"],
            phonetic: "",
            partOfSpeech: "",
            example: "You are free from blame.",
            translation: "你没有过错。 This food is free from artificial colors. 这个食物不含人工色素。"
        ),
        WordItem(
            english: "in the wild",
            chinese: "处于野生状态",
            acceptedChinese: ["处于野生状态"],
            acceptedEnglish: ["in the wild"],
            phonetic: "",
            partOfSpeech: "",
            example: "This animal lives out in the wild.",
            translation: "这个动物生活在野外。"
        ),
        WordItem(
            english: "rich in",
            chinese: "富含",
            acceptedChinese: ["富含"],
            acceptedEnglish: ["rich in"],
            phonetic: "",
            partOfSpeech: "",
            example: "This country is rich in resources.",
            translation: "这个国家资源丰富。"
        ),
    ]

    private static let base1Unit4: [WordItem] = [
        WordItem(
            english: "actually",
            chinese: "实际上；事实上",
            acceptedChinese: ["实际上；事实上", "实际上", "事实上"],
            acceptedEnglish: ["actually"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "What did she actually say?",
            translation: "她到底是怎么说的？ It’s not actually raining now. 其实现在并没有下雨。"
        ),
        WordItem(
            english: "discount",
            chinese: "折扣",
            acceptedChinese: ["折扣"],
            acceptedEnglish: ["discount"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "They were selling everything at a discount.",
            translation: "他们销售的所有商品都打折。"
        ),
        WordItem(
            english: "jacket",
            chinese: "夹克；上衣",
            acceptedChinese: ["夹克；上衣", "夹克", "上衣"],
            acceptedEnglish: ["jacket"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Tom wants to buy a jacket.",
            translation: "汤姆想买一件夹克。"
        ),
        WordItem(
            english: "manager",
            chinese: "经理；管理者",
            acceptedChinese: ["经理；管理者", "经理", "管理者"],
            acceptedEnglish: ["manager"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is a bank manager",
            translation: "他是银行经理。"
        ),
        WordItem(
            english: "pants",
            chinese: "裤子",
            acceptedChinese: ["裤子"],
            acceptedEnglish: ["pants"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She was wearing blue pants.",
            translation: "她穿着蓝色的裤子。"
        ),
        WordItem(
            english: "price",
            chinese: "价格；价钱",
            acceptedChinese: ["价格；价钱", "价格", "价钱"],
            acceptedEnglish: ["price"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What’s the price of this book?",
            translation: "这本书多少钱？"
        ),
        WordItem(
            english: "salesclerk",
            chinese: "售货员；店员",
            acceptedChinese: ["售货员；店员", "售货员", "店员"],
            acceptedEnglish: ["salesclerk"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I got a part-time job as a clerk.",
            translation: "我找到一个售货员的兼职工作。"
        ),
        WordItem(
            english: "a good deal",
            chinese: "合算的买卖",
            acceptedChinese: ["合算的买卖"],
            acceptedEnglish: ["a good deal"],
            phonetic: "",
            partOfSpeech: "",
            example: "I got a good deal on the car.",
            translation: "我这辆小汽车买得很划算。"
        ),
        WordItem(
            english: "check out sth.",
            chinese: "看一看；检查",
            acceptedChinese: ["看一看；检查", "看一看", "检查"],
            acceptedEnglish: ["check out sth.", "check out sth"],
            phonetic: "",
            partOfSpeech: "",
            example: "Check out the new website. It’s so good.",
            translation: "看一看这新网站，简直太棒了。"
        ),
        WordItem(
            english: "definitely",
            chinese: "确定地；肯定地",
            acceptedChinese: ["确定地；肯定地", "确定地", "肯定地"],
            acceptedEnglish: ["definitely"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "I definitely remember sending the letter.",
            translation: "我记得这封信肯定发出去了。"
        ),
        WordItem(
            english: "exactly",
            chinese: "正是如此；精确地",
            acceptedChinese: ["正是如此；精确地", "正是如此", "精确地"],
            acceptedEnglish: ["exactly"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "That’s exactly what I expected.",
            translation: "这正是我所期待的。"
        ),
        WordItem(
            english: "introduce",
            chinese: "介绍；提出",
            acceptedChinese: ["介绍；提出", "介绍", "提出"],
            acceptedEnglish: ["introduce"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Let me introduce myself. I am Anna.",
            translation: "自我介绍一下，我是安娜。"
        ),
        WordItem(
            english: "medium",
            chinese: "中号的；中等的",
            acceptedChinese: ["中号的；中等的", "中号的", "中等的"],
            acceptedEnglish: ["medium"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "—What size shirt does he wear? —Medium.",
            translation: "—他穿多大号的衬衫？ —中号。"
        ),
        WordItem(
            english: "normal",
            chinese: "正常的；正规的",
            acceptedChinese: ["正常的；正规的", "正常的", "正规的"],
            acceptedEnglish: ["normal"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "His temperature is normal.",
            translation: "他的体温正常。"
        ),
        WordItem(
            english: "per",
            chinese: "每（表数量、价格、时间等）",
            acceptedChinese: ["每", "每（表数量、价格、时间等）"],
            acceptedEnglish: ["per"],
            phonetic: "",
            partOfSpeech: "prep.",
            example: "He earns $1200 per week.",
            translation: "他每周挣1200美元。"
        ),
        WordItem(
            english: "promote",
            chinese: "晋升；促销",
            acceptedChinese: ["晋升；促销", "晋升", "促销"],
            acceptedEnglish: ["promote"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "He was promoted to the rank of captain.",
            translation: "他被提升为上尉。"
        ),
        WordItem(
            english: "sale",
            chinese: "卖；销售",
            acceptedChinese: ["卖；销售", "卖", "销售"],
            acceptedEnglish: ["sale"],
            phonetic: "",
            partOfSpeech: "n. & v.",
            example: "The use and sale of guns are illegal.",
            translation: "使用和销售枪支是违法的。"
        ),
        WordItem(
            english: "suit",
            chinese: "套装",
            acceptedChinese: ["套装"],
            acceptedEnglish: ["suit"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Emily needs to buy a business suit.",
            translation: "艾米丽需要买一套商务套装。"
        ),
        WordItem(
            english: "tag",
            chinese: "标签；标牌",
            acceptedChinese: ["标签；标牌", "标签", "标牌"],
            acceptedEnglish: ["tag"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Each coat in the store has a tag.",
            translation: "店里的每件衣服都有标签。"
        ),
        WordItem(
            english: "technician",
            chinese: "技师；技术人员",
            acceptedChinese: ["技师；技术人员", "技师", "技术人员"],
            acceptedEnglish: ["technician"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is a technician.",
            translation: "他是一个技师。"
        ),
        WordItem(
            english: "depend on",
            chinese: "取决于",
            acceptedChinese: ["取决于"],
            acceptedEnglish: ["depend on"],
            phonetic: "",
            partOfSpeech: "",
            example: "It would depend on the circumstance.",
            translation: "这要视情况而定。"
        ),
        WordItem(
            english: "dress shirt（",
            chinese: "男士）礼服衬衫",
            acceptedChinese: ["男士）礼服衬衫"],
            acceptedEnglish: ["dress shirt（"],
            phonetic: "",
            partOfSpeech: "",
            example: "I bought a dress shirt for my boy friend.",
            translation: "我给我男友买了一件礼服衬衫。"
        ),
        WordItem(
            english: "go with",
            chinese: "与……相配",
            acceptedChinese: ["与……相配"],
            acceptedEnglish: ["go with"],
            phonetic: "",
            partOfSpeech: "",
            example: "These shoes don’t go with the dress.",
            translation: "这双鞋子与这身服装不搭。"
        ),
        WordItem(
            english: "on sale",
            chinese: "促销；减价",
            acceptedChinese: ["促销；减价", "促销", "减价"],
            acceptedEnglish: ["on sale"],
            phonetic: "",
            partOfSpeech: "",
            example: "The new product is now on sale.",
            translation: "新产品现在正在促销。"
        ),
        WordItem(
            english: "pay for",
            chinese: "支付",
            acceptedChinese: ["支付"],
            acceptedEnglish: ["pay for"],
            phonetic: "",
            partOfSpeech: "",
            example: "I paid good money for this jacket.",
            translation: "这件夹克是我花大价钱买的。"
        ),
        WordItem(
            english: "bargain",
            chinese: "讲价钱；讨价还价",
            acceptedChinese: ["讲价钱；讨价还价", "讲价钱", "讨价还价"],
            acceptedEnglish: ["bargain"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I refuse to bargain over the price.",
            translation: "我拒绝讨价还价。"
        ),
        WordItem(
            english: "buyer",
            chinese: "买主；买方",
            acceptedChinese: ["买主；买方", "买主", "买方"],
            acceptedEnglish: ["buyer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Have you found a buyer for your house?",
            translation: "你的房子找到买主了吗？"
        ),
        WordItem(
            english: "cash",
            chinese: "现金；现款",
            acceptedChinese: ["现金；现款", "现金", "现款"],
            acceptedEnglish: ["cash"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "How much cash do you have with you?",
            translation: "你身上带着多少现金？"
        ),
        WordItem(
            english: "seller",
            chinese: "卖方",
            acceptedChinese: ["卖方"],
            acceptedEnglish: ["seller"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The little girl is a flower seller.",
            translation: "这个小姑娘是卖花的。"
        ),
        WordItem(
            english: "tip",
            chinese: "建议；窍门",
            acceptedChinese: ["建议；窍门", "建议", "窍门"],
            acceptedEnglish: ["tip"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Thank you for your tips on how to surf the Internet.",
            translation: "谢谢你教我如何上网。"
        ),
        WordItem(
            english: "department store",
            chinese: "百货公司；百货商店",
            acceptedChinese: ["百货公司；百货商店", "百货公司", "百货商店"],
            acceptedEnglish: ["department store"],
            phonetic: "",
            partOfSpeech: "",
            example: "Tom and I went to the department store today.",
            translation: "汤姆和我今天去了百货公司。"
        ),
        WordItem(
            english: "move down to",
            chinese: "调低至",
            acceptedChinese: ["调低至"],
            acceptedEnglish: ["move down to"],
            phonetic: "",
            partOfSpeech: "",
            example: "We have to move this student down to an easier class.",
            translation: "我们得把这个学生调到慢班去。"
        ),
        WordItem(
            english: "start from",
            chinese: "从……开始",
            acceptedChinese: ["从……开始"],
            acceptedEnglish: ["start from"],
            phonetic: "",
            partOfSpeech: "",
            example: "This project starts from raising money.",
            translation: "这个工程从筹钱开始。 I told him the whole story, from start to finish. 我把这事从头到尾全跟他说了。"
        ),
        WordItem(
            english: "walk away",
            chinese: "走开；离去",
            acceptedChinese: ["走开；离去", "走开", "离去"],
            acceptedEnglish: ["walk away"],
            phonetic: "",
            partOfSpeech: "",
            example: "When she spoke rudely, he walked away from her.",
            translation: "她口出恶语时，他就索性走开。"
        ),
    ]

    private static let base1Unit5: [WordItem] = [
        WordItem(
            english: "college",
            chinese: "大学；专科学校",
            acceptedChinese: ["大学；专科学校", "大学", "专科学校"],
            acceptedEnglish: ["college"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She is at college.",
            translation: "她在大学读书。"
        ),
        WordItem(
            english: "expert",
            chinese: "专家；行家",
            acceptedChinese: ["专家；行家", "专家", "行家"],
            acceptedEnglish: ["expert"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is an expert in economics.",
            translation: "他是个经济学专家。"
        ),
        WordItem(
            english: "hospital",
            chinese: "医院",
            acceptedChinese: ["医院"],
            acceptedEnglish: ["hospital"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I need to go to the hospital.",
            translation: "我需要去医院。"
        ),
        WordItem(
            english: "mall",
            chinese: "购物中心；商场",
            acceptedChinese: ["购物中心；商场", "购物中心", "商场"],
            acceptedEnglish: ["mall"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Let’s go to the mall.",
            translation: "我们去商场吧。"
        ),
        WordItem(
            english: "miss",
            chinese: "错过",
            acceptedChinese: ["错过"],
            acceptedEnglish: ["miss"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The house is at the next corner; you can’t miss it.",
            translation: "那房子就在下一个拐角，你不会错过的。"
        ),
        WordItem(
            english: "schedule",
            chinese: "时刻表；日程表",
            acceptedChinese: ["时刻表；日程表", "时刻表", "日程表"],
            acceptedEnglish: ["schedule"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What’s your schedule tomorrow?",
            translation: "你明天有什么安排？"
        ),
        WordItem(
            english: "street",
            chinese: "街道；大街",
            acceptedChinese: ["街道；大街", "街道", "大街"],
            acceptedEnglish: ["street"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She lives in Oxford street.",
            translation: "她住在牛津街。"
        ),
        WordItem(
            english: "town",
            chinese: "城镇",
            acceptedChinese: ["城镇"],
            acceptedEnglish: ["town"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He lives in a small town in China.",
            translation: "他住在中国的一个小镇上。"
        ),
        WordItem(
            english: "visit",
            chinese: "看望；拜访",
            acceptedChinese: ["看望；拜访", "看望", "拜访"],
            acceptedEnglish: ["visit"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I will visit an old friend today.",
            translation: "我今天要去看望一个老朋友。"
        ),
        WordItem(
            english: "campus",
            chinese: "（大学的）校园",
            acceptedChinese: ["校园", "（大学的）校园"],
            acceptedEnglish: ["campus"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Most students live on campus.",
            translation: "大部分学生都住在校园里。"
        ),
        WordItem(
            english: "coincidence",
            chinese: "巧合；同时发生",
            acceptedChinese: ["巧合；同时发生", "巧合", "同时发生"],
            acceptedEnglish: ["coincidence"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What a coincidence! I wasn’t expecting to see you here.",
            translation: "真巧！我没料到会在这里遇见你。"
        ),
        WordItem(
            english: "community college",
            chinese: "社区大学",
            acceptedChinese: ["社区大学"],
            acceptedEnglish: ["community college"],
            phonetic: "",
            partOfSpeech: "",
            example: "Ann will go to the community college.",
            translation: "安娜要去读社区大学。"
        ),
        WordItem(
            english: "Galleria Mall",
            chinese: "加乐利亚购物中心",
            acceptedChinese: ["加乐利亚购物中心"],
            acceptedEnglish: ["galleria mall"],
            phonetic: "",
            partOfSpeech: "",
            example: "Let’s go to the Galleria Mall.",
            translation: "一起去加乐利亚购物中心吧。"
        ),
        WordItem(
            english: "get off",
            chinese: "下车",
            acceptedChinese: ["下车"],
            acceptedEnglish: ["get off"],
            phonetic: "",
            partOfSpeech: "",
            example: "I get off at the next stop.",
            translation: "我下一站下车。"
        ),
        WordItem(
            english: "get to",
            chinese: "到达",
            acceptedChinese: ["到达"],
            acceptedEnglish: ["get to"],
            phonetic: "",
            partOfSpeech: "",
            example: "You must get to school on time.",
            translation: "你必须要准时到校。"
        ),
        WordItem(
            english: "get used to",
            chinese: "适应；习惯于",
            acceptedChinese: ["适应；习惯于", "适应", "习惯于"],
            acceptedEnglish: ["get used to"],
            phonetic: "",
            partOfSpeech: "",
            example: "Henry gets used  to Chinese food.",
            translation: "亨利开始习惯了中国食物。"
        ),
        WordItem(
            english: "Maple Street",
            chinese: "枫叶街",
            acceptedChinese: ["枫叶街"],
            acceptedEnglish: ["maple street"],
            phonetic: "",
            partOfSpeech: "",
            example: "I went to the Maple Street yesterday.",
            translation: "我昨天去了枫叶街。"
        ),
        WordItem(
            english: "Oak Street",
            chinese: "橡树街",
            acceptedChinese: ["橡树街"],
            acceptedEnglish: ["oak street"],
            phonetic: "",
            partOfSpeech: "",
            example: "Dan lives on Oak Street.",
            translation: "丹生活在橡树街。"
        ),
        WordItem(
            english: "pretty soon",
            chinese: "不久；很快",
            acceptedChinese: ["不久；很快", "不久", "很快"],
            acceptedEnglish: ["pretty soon"],
            phonetic: "",
            partOfSpeech: "",
            example: "I have to find a new apartment pretty soon.",
            translation: "我很快就得找个新住处了。"
        ),
        WordItem(
            english: "blog",
            chinese: "网络日志；博客",
            acceptedChinese: ["网络日志；博客", "网络日志", "博客"],
            acceptedEnglish: ["blog"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Tom wrote a blog yesterday.",
            translation: "汤姆昨天写了篇博客。"
        ),
        WordItem(
            english: "book",
            chinese: "预订；预约",
            acceptedChinese: ["预订；预约", "预订", "预约"],
            acceptedEnglish: ["book"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The flight is full booked.",
            translation: "这次航班的票已经全部预订完了。"
        ),
        WordItem(
            english: "cyclist",
            chinese: "骑自行车者",
            acceptedChinese: ["骑自行车者"],
            acceptedEnglish: ["cyclist"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The road was crowded with cyclists.",
            translation: "马路上满是骑自行车的人。"
        ),
        WordItem(
            english: "destination",
            chinese: "目的地；终点",
            acceptedChinese: ["目的地；终点", "目的地", "终点"],
            acceptedEnglish: ["destination"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It is a popular holiday destination.",
            translation: "这是个受欢迎的度假胜地。"
        ),
        WordItem(
            english: "excellent",
            chinese: "极好的；卓越的",
            acceptedChinese: ["极好的；卓越的", "极好的", "卓越的"],
            acceptedEnglish: ["excellent"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It is an excellent book.",
            translation: "这是一本极好的书。"
        ),
        WordItem(
            english: "list",
            chinese: "列出",
            acceptedChinese: ["列出"],
            acceptedEnglish: ["list"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Mother listed the items she wanted to buy.",
            translation: "妈妈列出了她想买的东西。"
        ),
        WordItem(
            english: "network",
            chinese: "网络；网状系统",
            acceptedChinese: ["网络；网状系统", "网络", "网状系统"],
            acceptedEnglish: ["network"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We have developed marketing networks.",
            translation: "我们已经发展了销售网络。"
        ),
        WordItem(
            english: "parking",
            chinese: "停车",
            acceptedChinese: ["停车"],
            acceptedEnglish: ["parking"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There is no parking.",
            translation: "此处禁止停车。"
        ),
        WordItem(
            english: "path",
            chinese: "小道；小径",
            acceptedChinese: ["小道；小径", "小道", "小径"],
            acceptedEnglish: ["path"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We walked along a garden path.",
            translation: "我们走在花园小道上。"
        ),
        WordItem(
            english: "sight",
            chinese: "风景；名胜",
            acceptedChinese: ["风景；名胜", "风景", "名胜"],
            acceptedEnglish: ["sight"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We will go to Paris to see the sights.",
            translation: "我们将去巴黎看那里的美景。"
        ),
        WordItem(
            english: "stand",
            chinese: "出租车站；公共汽车站",
            acceptedChinese: ["出租车站；公共汽车站", "出租车站", "公共汽车站"],
            acceptedEnglish: ["stand"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We are at a stand for taxis.",
            translation: "我们在出租车站等出租车。"
        ),
        WordItem(
            english: "tourist",
            chinese: "游客",
            acceptedChinese: ["游客"],
            acceptedEnglish: ["tourist"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There are many tourists here.",
            translation: "这里有许多游客。"
        ),
        WordItem(
            english: "get around",
            chinese: "出行；各处走动",
            acceptedChinese: ["出行；各处走动", "出行", "各处走动"],
            acceptedEnglish: ["get around"],
            phonetic: "",
            partOfSpeech: "",
            example: "She gets around with the help of a stick.",
            translation: "她拄着拐杖四处走动。"
        ),
        WordItem(
            english: "cable car",
            chinese: "缆车；索道车",
            acceptedChinese: ["缆车；索道车", "缆车", "索道车"],
            acceptedEnglish: ["cable car"],
            phonetic: "",
            partOfSpeech: "",
            example: "Visitors can reach destinations by the cable car in San Francisco.",
            translation: "游客在旧金山可乘坐缆车到达目的地。"
        ),
        WordItem(
            english: "San Francisco",
            chinese: "旧金山",
            acceptedChinese: ["旧金山"],
            acceptedEnglish: ["san francisco"],
            phonetic: "",
            partOfSpeech: "",
            example: "Jim comes from San Francisco.",
            translation: "吉姆来自旧金山。"
        ),
    ]

    private static let base1Unit6: [WordItem] = [
        WordItem(
            english: "aspirin",
            chinese: "阿司匹林（退热镇痛消炎药）",
            acceptedChinese: ["阿司匹林", "阿司匹林（退热镇痛消炎药）"],
            acceptedEnglish: ["aspirin"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Take  a couple of aspirin tablets for headache.",
            translation: "头痛服两片阿司匹林。"
        ),
        WordItem(
            english: "drugstore",
            chinese: "药店；药房",
            acceptedChinese: ["药店；药房", "药店", "药房"],
            acceptedEnglish: ["drugstore"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "You can buy this medicine in any drugstore.",
            translation: "你可以从任何一家药店买到这种药。"
        ),
        WordItem(
            english: "energy",
            chinese: "精力；活力",
            acceptedChinese: ["精力；活力", "精力", "活力"],
            acceptedEnglish: ["energy"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She’s always full of energy.",
            translation: "她总是充满活力。"
        ),
        WordItem(
            english: "exercise",
            chinese: "运动；锻炼",
            acceptedChinese: ["运动；锻炼", "运动", "锻炼"],
            acceptedEnglish: ["exercise"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Swimming is a good exercise.",
            translation: "游泳是一项有益的运动。"
        ),
        WordItem(
            english: "fix",
            chinese: "解决（问题）",
            acceptedChinese: ["解决", "解决（问题）"],
            acceptedEnglish: ["fix"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I’ve fixed the problem.",
            translation: "我已经解决了这个问题。"
        ),
        WordItem(
            english: "headache",
            chinese: "头痛",
            acceptedChinese: ["头痛"],
            acceptedEnglish: ["headache"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I have a bad headache.",
            translation: "我头痛得厉害。"
        ),
        WordItem(
            english: "stress",
            chinese: "压力；忧虑",
            acceptedChinese: ["压力；忧虑", "压力", "忧虑"],
            acceptedEnglish: ["stress"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Louis suffers from stress.",
            translation: "路易斯压力很大。"
        ),
        WordItem(
            english: "symptom",
            chinese: "症状；征兆",
            acceptedChinese: ["症状；征兆", "症状", "征兆"],
            acceptedEnglish: ["symptom"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Fever is a symptom of illness.",
            translation: "发烧是一种病症。"
        ),
        WordItem(
            english: "vital signs",
            chinese: "生命体征",
            acceptedChinese: ["生命体征"],
            acceptedEnglish: ["vital signs"],
            phonetic: "",
            partOfSpeech: "",
            example: "All your vital signs are normal.",
            translation: "你的生命体征都很正常。"
        ),
        WordItem(
            english: "appreciate",
            chinese: "感激；欣赏",
            acceptedChinese: ["感激；欣赏", "感激", "欣赏"],
            acceptedEnglish: ["appreciate"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Your support is greatly appreciated.",
            translation: "十分感谢你的支持。"
        ),
        WordItem(
            english: "backache",
            chinese: "背痛",
            acceptedChinese: ["背痛"],
            acceptedEnglish: ["backache"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I have a bad backache.",
            translation: "我背痛得厉害。"
        ),
        WordItem(
            english: "ibuprofen",
            chinese: "布洛芬（镇痛药）",
            acceptedChinese: ["布洛芬", "布洛芬（镇痛药）"],
            acceptedEnglish: ["ibuprofen"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "You need to take ibuprofen.",
            translation: "你需要服用布洛芬。"
        ),
        WordItem(
            english: "inability",
            chinese: "无法；没能力",
            acceptedChinese: ["无法；没能力", "无法", "没能力"],
            acceptedEnglish: ["inability"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Some families go without medical treatment because of their inability to pay.",
            translation: "有些家庭应无力支付医疗费用而得不到治疗。"
        ),
        WordItem(
            english: "reliever",
            chinese: "缓解物",
            acceptedChinese: ["缓解物"],
            acceptedEnglish: ["reliever"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Exercise is another great stress-reliever.",
            translation: "做运动也是一个很好的减压方式。"
        ),
        WordItem(
            english: "prescribe",
            chinese: "开（药）；给……开处方",
            acceptedChinese: ["开；给……开处方", "开", "给……开处方", "开（药）；给……开处方"],
            acceptedEnglish: ["prescribe"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The doctor prescribed some pills for me.",
            translation: "医生给我开了些药。"
        ),
        WordItem(
            english: "pulse",
            chinese: "脉搏",
            acceptedChinese: ["脉搏"],
            acceptedEnglish: ["pulse"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I have a rapid pulse.",
            translation: "我的脉搏很快。"
        ),
        WordItem(
            english: "all the time",
            chinese: "始终；一直",
            acceptedChinese: ["始终；一直", "始终", "一直"],
            acceptedEnglish: ["all the time"],
            phonetic: "",
            partOfSpeech: "",
            example: "They were laughing all the time.",
            translation: "他们一直笑个不停。"
        ),
        WordItem(
            english: "as prescribed",
            chinese: "按处方（使用）",
            acceptedChinese: ["按处方", "按处方（使用）"],
            acceptedEnglish: ["as prescribed"],
            phonetic: "",
            partOfSpeech: "",
            example: "The effectiveness of the drugs depends heavily upon taking them exactly as prescribed.",
            translation: "药效很大程度上取决于是否完全按规定服用。"
        ),
        WordItem(
            english: "at least",
            chinese: "至少",
            acceptedChinese: ["至少"],
            acceptedEnglish: ["at least"],
            phonetic: "",
            partOfSpeech: "",
            example: "He drank at least half a bottle of whisky.",
            translation: "他至少喝了半瓶威士忌酒。"
        ),
        WordItem(
            english: "heart rate",
            chinese: "心率",
            acceptedChinese: ["心率"],
            acceptedEnglish: ["heart rate"],
            phonetic: "",
            partOfSpeech: "",
            example: "His heart rate is now normal.",
            translation: "他的心率现在正常了。"
        ),
        WordItem(
            english: "pain reliever",
            chinese: "止痛药",
            acceptedChinese: ["止痛药"],
            acceptedEnglish: ["pain reliever"],
            phonetic: "",
            partOfSpeech: "",
            example: "He needs to take a pain reliever.",
            translation: "他需要服用一片止痛药。"
        ),
        WordItem(
            english: "take one’s pulse",
            chinese: "号脉；把脉",
            acceptedChinese: ["号脉；把脉", "号脉", "把脉"],
            acceptedEnglish: ["take one’s pulse", "take one's pulse"],
            phonetic: "",
            partOfSpeech: "",
            example: "The doctor took my pulse.",
            translation: "医生给我把了脉。"
        ),
        WordItem(
            english: "accept",
            chinese: "接受；承认",
            acceptedChinese: ["接受；承认", "接受", "承认"],
            acceptedEnglish: ["accept"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "They offered me a job and I accepted.",
            translation: "他们给我提供了一份工作，我接受了。"
        ),
        WordItem(
            english: "calm",
            chinese: "平静的；心平气和的",
            acceptedChinese: ["平静的；心平气和的", "平静的", "心平气和的"],
            acceptedEnglish: ["calm"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He remained calm in an emergency situation.",
            translation: "他在情况危急时仍始终保持镇静。"
        ),
        WordItem(
            english: "deal with",
            chinese: "对付；处理",
            acceptedChinese: ["对付；处理", "对付", "处理"],
            acceptedEnglish: ["deal with"],
            phonetic: "",
            partOfSpeech: "",
            example: "He’s good at dealing with pressure.",
            translation: "他善于应付压力。"
        ),
        WordItem(
            english: "fail",
            chinese: "失败；未做到",
            acceptedChinese: ["失败；未做到", "失败", "未做到"],
            acceptedEnglish: ["fail"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I failed to persuade him.",
            translation: "我没能说服他。"
        ),
        WordItem(
            english: "ignore",
            chinese: "忽视；不理",
            acceptedChinese: ["忽视；不理", "忽视", "不理"],
            acceptedEnglish: ["ignore"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Henry ignored Jack’s question.",
            translation: "亨利对杰克的问题置之不理。"
        ),
        WordItem(
            english: "indeed",
            chinese: "真正地；的确",
            acceptedChinese: ["真正地；的确", "真正地", "的确"],
            acceptedEnglish: ["indeed"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "Thank you very much indeed!",
            translation: "真的感谢您！"
        ),
        WordItem(
            english: "lonely",
            chinese: "孤独的；寂寞的",
            acceptedChinese: ["孤独的；寂寞的", "孤独的", "寂寞的"],
            acceptedEnglish: ["lonely"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "There is a lonely old man.",
            translation: "那里有个孤单的老人。"
        ),
        WordItem(
            english: "nervous",
            chinese: "紧张的；焦虑不安的",
            acceptedChinese: ["紧张的；焦虑不安的", "紧张的", "焦虑不安的"],
            acceptedEnglish: ["nervous"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I felt nervous before the interview.",
            translation: "面试前我感到非常紧张。"
        ),
        WordItem(
            english: "politely",
            chinese: "有礼貌地；客气地",
            acceptedChinese: ["有礼貌地；客气地", "有礼貌地", "客气地"],
            acceptedEnglish: ["politely"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "He moved his hat politely when he saw her.",
            translation: "他看见她时彬彬有礼地脱帽致敬。"
        ),
        WordItem(
            english: "shout",
            chinese: "大声喊叫",
            acceptedChinese: ["大声喊叫"],
            acceptedEnglish: ["shout"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I wish you’d stop shouting at the children.",
            translation: "我希望你别再对孩子们大声嚷嚷了。"
        ),
        WordItem(
            english: "totally",
            chinese: "完全地；彻底地",
            acceptedChinese: ["完全地；彻底地", "完全地", "彻底地"],
            acceptedEnglish: ["totally"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "This behavior is totally unacceptable.",
            translation: "这种行为是完全不能接受的。"
        ),
        WordItem(
            english: "go with the flow",
            chinese: "随大溜；从众",
            acceptedChinese: ["随大溜；从众", "随大溜", "从众"],
            acceptedEnglish: ["go with the flow"],
            phonetic: "",
            partOfSpeech: "",
            example: "I don’t mind. I’ll just go with the flow.",
            translation: "我无所谓，我随大家好了。"
        ),
        WordItem(
            english: "keep a clear head",
            chinese: "保持清醒的头脑",
            acceptedChinese: ["保持清醒的头脑"],
            acceptedEnglish: ["keep a clear head"],
            phonetic: "",
            partOfSpeech: "",
            example: "It is important to keep a clear head.",
            translation: "保持清醒的头脑很重要。"
        ),
        WordItem(
            english: "out of luck",
            chinese: "不走运；运气不好",
            acceptedChinese: ["不走运；运气不好", "不走运", "运气不好"],
            acceptedEnglish: ["out of luck"],
            phonetic: "",
            partOfSpeech: "",
            example: "You’re out of luck. She left ten minutes ago.",
            translation: "你真不走运，她十分钟前才离开。"
        ),
    ]

    private static let base1Unit7: [WordItem] = [
        WordItem(
            english: "ad",
            chinese: "广告",
            acceptedChinese: ["广告"],
            acceptedEnglish: ["ad"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We put an ad in the local paper.",
            translation: "我们在当地报纸上登了一则广告。"
        ),
        WordItem(
            english: "benefit",
            chinese: "（常用复数）福利；补贴",
            acceptedChinese: ["福利；补贴", "福利", "补贴", "（常用复数）福利；补贴"],
            acceptedEnglish: ["benefit"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The benefits include free health insurance.",
            translation: "福利包括免费的健康保险。"
        ),
        WordItem(
            english: "clinic",
            chinese: "诊所；门诊部",
            acceptedChinese: ["诊所；门诊部", "诊所", "门诊部"],
            acceptedEnglish: ["clinic"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I need to go to the clinic.",
            translation: "我需要去诊所。"
        ),
        WordItem(
            english: "compare",
            chinese: "比较；对比",
            acceptedChinese: ["比较；对比", "比较", "对比"],
            acceptedEnglish: ["compare"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "We compared the two reports carefully.",
            translation: "我们仔细比较了两个报告。"
        ),
        WordItem(
            english: "custodian",
            chinese: "管理员；看门人",
            acceptedChinese: ["管理员；看门人", "管理员", "看门人"],
            acceptedEnglish: ["custodian"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "James is a museum’s custodian.",
            translation: "詹姆斯是博物馆的管理员。"
        ),
        WordItem(
            english: "customer",
            chinese: "顾客；客户",
            acceptedChinese: ["顾客；客户", "顾客", "客户"],
            acceptedEnglish: ["customer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "They know me because I am a regular customer.",
            translation: "他们都认识我，因为我是老顾客。"
        ),
        WordItem(
            english: "dental",
            chinese: "牙齿的",
            acceptedChinese: ["牙齿的"],
            acceptedEnglish: ["dental"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Dental care used to be free in the clinic.",
            translation: "这个诊所的牙齿护理过去是免费的。"
        ),
        WordItem(
            english: "receptionist",
            chinese: "接待员",
            acceptedChinese: ["接待员"],
            acceptedEnglish: ["receptionist"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Make another appointment with the receptionist.",
            translation: "同接待员再预约一次吧。"
        ),
        WordItem(
            english: "salary",
            chinese: "薪金；工资",
            acceptedChinese: ["薪金；工资", "薪金", "工资"],
            acceptedEnglish: ["salary"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She earns a high salary.",
            translation: "她工资很高。"
        ),
        WordItem(
            english: "vacation",
            chinese: "假期；休假",
            acceptedChinese: ["假期；休假", "假期", "休假"],
            acceptedEnglish: ["vacation"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She is on vacation in Paris.",
            translation: "她正在巴黎度假。"
        ),
        WordItem(
            english: "paid vacation",
            chinese: "带薪休假",
            acceptedChinese: ["带薪休假"],
            acceptedEnglish: ["paid vacation"],
            phonetic: "",
            partOfSpeech: "",
            example: "The job includes two weeks’ paid vacation.",
            translation: "这份工作有两周的带薪休假。"
        ),
        WordItem(
            english: "classify",
            chinese: "将……分类",
            acceptedChinese: ["将……分类"],
            acceptedEnglish: ["classify"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The books in the library are classified.",
            translation: "图书馆的书是分类的。"
        ),
        WordItem(
            english: "imagine",
            chinese: "设想；想象",
            acceptedChinese: ["设想；想象", "设想", "想象"],
            acceptedEnglish: ["imagine"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Imagine life without water.",
            translation: "想象一下没有水的生活。"
        ),
        WordItem(
            english: "insurance",
            chinese: "保险",
            acceptedChinese: ["保险"],
            acceptedEnglish: ["insurance"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "You need to pay insurance on your house.",
            translation: "你需要交住房保险金。"
        ),
        WordItem(
            english: "mop",
            chinese: "用拖把拖（地板）",
            acceptedChinese: ["用拖把拖", "用拖把拖（地板）"],
            acceptedEnglish: ["mop"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "She wiped all the surfaces and mopped the floor.",
            translation: "她把所有陈设都擦干净，还拖了地板。"
        ),
        WordItem(
            english: "odd",
            chinese: "奇怪的；奇特的",
            acceptedChinese: ["奇怪的；奇特的", "奇怪的", "奇特的"],
            acceptedEnglish: ["odd"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "What an odd shell!",
            translation: "多么奇特的贝壳！"
        ),
        WordItem(
            english: "staple",
            chinese: "用订书钉装订",
            acceptedChinese: ["用订书钉装订"],
            acceptedEnglish: ["staple"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Please staple the sheets together.",
            translation: "请用订书针把活页材料钉在一起。"
        ),
        WordItem(
            english: "classified ad（",
            chinese: "报纸上的）分类广告",
            acceptedChinese: ["报纸上的）分类广告"],
            acceptedEnglish: ["classified ad（"],
            phonetic: "",
            partOfSpeech: "",
            example: "You can email us to place a classified ad.",
            translation: "你可以给我们发电子邮件，登一则分类广告。"
        ),
        WordItem(
            english: "It depends.",
            chinese: "那得看情况。",
            acceptedChinese: ["那得看情况。"],
            acceptedEnglish: ["it depends.", "it depends"],
            phonetic: "",
            partOfSpeech: "",
            example: "I don’t know if we can help—it depends.",
            translation: "我不知道我们能不能帮上忙，那得看情况。"
        ),
        WordItem(
            english: "make money",
            chinese: "赚钱",
            acceptedChinese: ["赚钱"],
            acceptedEnglish: ["make money"],
            phonetic: "",
            partOfSpeech: "",
            example: "He is intent on making money.",
            translation: "他一心想赚钱。"
        ),
        WordItem(
            english: "of one’s own",
            chinese: "某人自己的",
            acceptedChinese: ["某人自己的"],
            acceptedEnglish: ["of one’s own", "of one's own"],
            phonetic: "",
            partOfSpeech: "",
            example: "I want to have a horse of my own.",
            translation: "我想要一匹属于自己的马。"
        ),
        WordItem(
            english: "based",
            chinese: "以……为主要成分的",
            acceptedChinese: ["以……为主要成分的"],
            acceptedEnglish: ["based"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It is a class-based society.",
            translation: "这是个以阶级为主的社会。"
        ),
        WordItem(
            english: "bug",
            chinese: "故障；毛病",
            acceptedChinese: ["故障；毛病", "故障", "毛病"],
            acceptedEnglish: ["bug"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There is a bug in this software.",
            translation: "这个软件有故障。"
        ),
        WordItem(
            english: "career",
            chinese: "职业；事业",
            acceptedChinese: ["职业；事业", "职业", "事业"],
            acceptedEnglish: ["career"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What made you decide on a career as a teacher?",
            translation: "是什么让你选择成为一名教师？"
        ),
        WordItem(
            english: "collect",
            chinese: "收集；采集",
            acceptedChinese: ["收集；采集", "收集", "采集"],
            acceptedEnglish: ["collect"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Tom likes to collect stamps.",
            translation: "汤姆喜欢集邮。"
        ),
        WordItem(
            english: "diver",
            chinese: "潜水员；潜水者",
            acceptedChinese: ["潜水员；潜水者", "潜水员", "潜水者"],
            acceptedEnglish: ["diver"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is a deep-sea diver.",
            translation: "他是名深海潜水员。"
        ),
        WordItem(
            english: "earn",
            chinese: "挣（钱）",
            acceptedChinese: ["挣", "挣（钱）"],
            acceptedEnglish: ["earn"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "She earns 30 dollars a day.",
            translation: "她每天赚30美元。"
        ),
        WordItem(
            english: "ethical",
            chinese: "合乎道德的；道德上正确的",
            acceptedChinese: ["合乎道德的；道德上正确的", "合乎道德的", "道德上正确的"],
            acceptedEnglish: ["ethical"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Is it ethical to promote cigarettes?",
            translation: "推销香烟合乎道德吗？"
        ),
        WordItem(
            english: "hacker",
            chinese: "（ 计算机）黑客",
            acceptedChinese: ["黑客", "（ 计算机）黑客"],
            acceptedEnglish: ["hacker"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "A hacker had managed to get into the system.",
            translation: "一个黑客侵入了系统。"
        ),
        WordItem(
            english: "honest",
            chinese: "诚实的；正直的",
            acceptedChinese: ["诚实的；正直的", "诚实的", "正直的"],
            acceptedEnglish: ["honest"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He is an honest man.",
            translation: "他是个诚实的男人。"
        ),
        WordItem(
            english: "professional",
            chinese: "职业的；专业的",
            acceptedChinese: ["职业的；专业的", "职业的", "专业的"],
            acceptedEnglish: ["professional"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He started his professional life as an actor.",
            translation: "他开始了自己的职业演员生涯。"
        ),
        WordItem(
            english: "remove",
            chinese: "消除；除掉",
            acceptedChinese: ["消除；除掉", "消除", "除掉"],
            acceptedEnglish: ["remove"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "She has had the tumor removed.",
            translation: "她已经切除了肿瘤。"
        ),
        WordItem(
            english: "sculptor",
            chinese: "雕刻家；雕塑家",
            acceptedChinese: ["雕刻家；雕塑家", "雕刻家", "雕塑家"],
            acceptedEnglish: ["sculptor"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is one of the best known sculptors.",
            translation: "他是最著名的雕刻家之一。"
        ),
        WordItem(
            english: "sculpture",
            chinese: "雕塑；雕像",
            acceptedChinese: ["雕塑；雕像", "雕塑", "雕像"],
            acceptedEnglish: ["sculpture"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There are many famous sculptures in this city.",
            translation: "这座城市里有许多著名的雕像。"
        ),
        WordItem(
            english: "unusual",
            chinese: "不寻常的",
            acceptedChinese: ["不寻常的"],
            acceptedEnglish: ["unusual"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "She has a very unusual name.",
            translation: "她的名字很不寻常。"
        ),
        WordItem(
            english: "wedding",
            chinese: "婚礼",
            acceptedChinese: ["婚礼"],
            acceptedEnglish: ["wedding"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Have you been invited to their wedding?",
            translation: "他们有没有邀请你参加婚礼？"
        ),
        WordItem(
            english: "far away",
            chinese: "遥远的",
            acceptedChinese: ["遥远的"],
            acceptedEnglish: ["far away"],
            phonetic: "",
            partOfSpeech: "",
            example: "He is far away from his wife and children.",
            translation: "他远离妻小。"
        ),
        WordItem(
            english: "get into",
            chinese: "进入",
            acceptedChinese: ["进入"],
            acceptedEnglish: ["get into"],
            phonetic: "",
            partOfSpeech: "",
            example: "Children can get into the museum for free.",
            translation: "儿童可免费进博物馆参观。"
        ),
        WordItem(
            english: "golf ball",
            chinese: "高尔夫球",
            acceptedChinese: ["高尔夫球"],
            acceptedEnglish: ["golf ball"],
            phonetic: "",
            partOfSpeech: "",
            example: "A golf ball is a small, hard white ball.",
            translation: "高尔夫球是个坚硬的白色小球。"
        ),
        WordItem(
            english: "pick up",
            chinese: "捡起；拿起",
            acceptedChinese: ["捡起；拿起", "捡起", "拿起"],
            acceptedEnglish: ["pick up"],
            phonetic: "",
            partOfSpeech: "",
            example: "As she picked up the envelope, a key dropped out.",
            translation: "她捡起信封时，一把钥匙掉了出来。"
        ),
    ]

    private static let base1Unit8: [WordItem] = [
        WordItem(
            english: "assignment",
            chinese: "作业；任务",
            acceptedChinese: ["作业；任务", "作业", "任务"],
            acceptedEnglish: ["assignment"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "What is today’s assignment?",
            translation: "今天的作业是什么？"
        ),
        WordItem(
            english: "binder",
            chinese: "活页夹",
            acceptedChinese: ["活页夹"],
            acceptedEnglish: ["binder"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I need two binders.",
            translation: "我需要两个活页夹。"
        ),
        WordItem(
            english: "divider",
            chinese: "（文件夹里的）分隔卡",
            acceptedChinese: ["分隔卡", "（文件夹里的）分隔卡"],
            acceptedEnglish: ["divider"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Benny needs five dividers.",
            translation: "班尼需要五个分隔卡。"
        ),
        WordItem(
            english: "memorize",
            chinese: "记住；熟记",
            acceptedChinese: ["记住；熟记", "记住", "熟记"],
            acceptedEnglish: ["memorize"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "She was memorizing a poem.",
            translation: "她正在背诵一首诗。"
        ),
        WordItem(
            english: "notebook",
            chinese: "笔记本",
            acceptedChinese: ["笔记本"],
            acceptedEnglish: ["notebook"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Frank bought some notebooks.",
            translation: "弗兰克买了几本笔记本。"
        ),
        WordItem(
            english: "organized",
            chinese: "有条理的；有序的",
            acceptedChinese: ["有条理的；有序的", "有条理的", "有序的"],
            acceptedEnglish: ["organized"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It is a well-organized office.",
            translation: "这是一个井然有序的办公室。"
        ),
        WordItem(
            english: "summary",
            chinese: "总结；摘要",
            acceptedChinese: ["总结；摘要", "总结", "摘要"],
            acceptedEnglish: ["summary"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The following is a summary of our conclusions.",
            translation: "现将我们的结论总结如下。"
        ),
        WordItem(
            english: "test",
            chinese: "测试；测验",
            acceptedChinese: ["测试；测验", "测试", "测验"],
            acceptedEnglish: ["test"],
            phonetic: "",
            partOfSpeech: "n. & v.",
            example: "We have a math test tomorrow.",
            translation: "我们明天有个数学考试。"
        ),
        WordItem(
            english: "read through",
            chinese: "通读；从头到尾仔细阅读",
            acceptedChinese: ["通读；从头到尾仔细阅读", "通读", "从头到尾仔细阅读"],
            acceptedEnglish: ["read through"],
            phonetic: "",
            partOfSpeech: "",
            example: "Read through the contract.",
            translation: "仔细通读这个合同。"
        ),
        WordItem(
            english: "article",
            chinese: "文章；论文",
            acceptedChinese: ["文章；论文", "文章", "论文"],
            acceptedEnglish: ["article"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It is an article on Chinese food.",
            translation: "这是一篇关于中国食物的文章。"
        ),
        WordItem(
            english: "handout",
            chinese: "（分发的）材料",
            acceptedChinese: ["材料", "（分发的）材料"],
            acceptedEnglish: ["handout"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Please read the handout.",
            translation: "请看一下发下来的材料。"
        ),
        WordItem(
            english: "term",
            chinese: "专有名词；术语",
            acceptedChinese: ["专有名词；术语", "专有名词", "术语"],
            acceptedEnglish: ["term"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We need to memorize many medical terms.",
            translation: "我们需要背诵许多医学专有名词。"
        ),
        WordItem(
            english: "a package of",
            chinese: "一包；一盒",
            acceptedChinese: ["一包；一盒", "一包", "一盒"],
            acceptedEnglish: ["a package of"],
            phonetic: "",
            partOfSpeech: "",
            example: "There is a large package of books.",
            translation: "这有一大包书。"
        ),
        WordItem(
            english: "get organized",
            chinese: "变得井井有条；变得有条理",
            acceptedChinese: ["变得井井有条；变得有条理", "变得井井有条", "变得有条理"],
            acceptedEnglish: ["get organized"],
            phonetic: "",
            partOfSpeech: "",
            example: "It is easy to get organized.",
            translation: "变得井井有条是很简单的。"
        ),
        WordItem(
            english: "right now",
            chinese: "马上",
            acceptedChinese: ["马上"],
            acceptedEnglish: ["right now"],
            phonetic: "",
            partOfSpeech: "",
            example: "We need to go home right now.",
            translation: "我们需要马上回家。"
        ),
        WordItem(
            english: "App",
            chinese: "（ 手机）应用程序（application 的缩写）",
            acceptedChinese: ["应用程序", "（ 手机）应用程序（application 的缩写）"],
            acceptedEnglish: ["app"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It is a perfect app for students.",
            translation: "对于学生而言，这是个理想的应用程序。"
        ),
        WordItem(
            english: "calendar",
            chinese: "日程表；日历",
            acceptedChinese: ["日程表；日历", "日程表", "日历"],
            acceptedEnglish: ["calendar"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I had a full calendar today.",
            translation: "我今天的日程安排得满满的。"
        ),
        WordItem(
            english: "convenient",
            chinese: "方便的；便利的",
            acceptedChinese: ["方便的；便利的", "方便的", "便利的"],
            acceptedEnglish: ["convenient"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It is convenient to go around by bus.",
            translation: "乘公共汽车出行很方便。"
        ),
        WordItem(
            english: "donate",
            chinese: "捐赠；捐献",
            acceptedChinese: ["捐赠；捐献", "捐赠", "捐献"],
            acceptedEnglish: ["donate"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "He donated $100 to the charity.",
            translation: "他给慈善机构捐了100美元。"
        ),
        WordItem(
            english: "similar",
            chinese: "相似的；类似的",
            acceptedChinese: ["相似的；类似的", "相似的", "类似的"],
            acceptedEnglish: ["similar"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "My problems are very similar to yours.",
            translation: "我的问题跟你的差不多。"
        ),
        WordItem(
            english: "stressful",
            chinese: "紧张的；充满压力的",
            acceptedChinese: ["紧张的；充满压力的", "紧张的", "充满压力的"],
            acceptedEnglish: ["stressful"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It is a stressful job.",
            translation: "这是个压力很大的工作。"
        ),
        WordItem(
            english: "topic",
            chinese: "话题；题目",
            acceptedChinese: ["话题；题目", "话题", "题目"],
            acceptedEnglish: ["topic"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The environment is a popular topic.",
            translation: "环境是一个热门话题。"
        ),
        WordItem(
            english: "plan out（",
            chinese: "周密地）计划",
            acceptedChinese: ["周密地）计划"],
            acceptedEnglish: ["plan out（"],
            phonetic: "",
            partOfSpeech: "",
            example: "Plan out your route before you go.",
            translation: "出发前要计划好你的路线。"
        ),
        WordItem(
            english: "throw away",
            chinese: "扔掉；丢弃",
            acceptedChinese: ["扔掉；丢弃", "扔掉", "丢弃"],
            acceptedEnglish: ["throw away"],
            phonetic: "",
            partOfSpeech: "",
            example: "Don’t throw away your old clothes.",
            translation: "不要丢掉你的旧衣服。"
        ),
        WordItem(
            english: "to-do list",
            chinese: "待办事项清单",
            acceptedChinese: ["待办事项清单"],
            acceptedEnglish: ["to-do list"],
            phonetic: "",
            partOfSpeech: "",
            example: "You need to make a to-do list.",
            translation: "你需要制作一个待办事项清单。"
        ),
    ]

    private static let base2Unit1: [WordItem] = [
        WordItem(
            english: "aunt",
            chinese: "姨母；姑母；舅母；伯母；婶母",
            acceptedChinese: ["姨母；姑母；舅母；伯母；婶母", "姨母", "姑母", "舅母", "伯母", "婶母"],
            acceptedEnglish: ["aunt"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "That pretty woman is my aunt.",
            translation: "那个漂亮的女人是我姨妈。"
        ),
        WordItem(
            english: "brother-in-law",
            chinese: "大伯子；小叔子；姐夫；妹",
            acceptedChinese: ["大伯子；小叔子；姐夫；妹", "大伯子", "小叔子", "姐夫", "妹"],
            acceptedEnglish: ["brother-in-law"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is my brother-in-law.",
            translation: "他是我的大伯子。"
        ),
        WordItem(
            english: "cousin",
            chinese: "堂兄弟；表兄弟；堂姐妹；表姐妹",
            acceptedChinese: ["堂兄弟；表兄弟；堂姐妹；表姐妹", "堂兄弟", "表兄弟", "堂姐妹", "表姐妹"],
            acceptedEnglish: ["cousin"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is a distant cousin of mine.",
            translation: "他是我的远房表亲。"
        ),
        WordItem(
            english: "frame",
            chinese: "框架；边框",
            acceptedChinese: ["框架；边框", "框架", "边框"],
            acceptedEnglish: ["frame"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The trees make a pleasant frame to the house.",
            translation: "树环绕着房子，令人心旷神怡。"
        ),
        WordItem(
            english: "grandparent",
            chinese: "祖父母；外祖父母",
            acceptedChinese: ["祖父母；外祖父母", "祖父母", "外祖父母"],
            acceptedEnglish: ["grandparent"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My grandparents are both very kind.",
            translation: "我的祖父母都很友善。"
        ),
        WordItem(
            english: "husband",
            chinese: "丈夫",
            acceptedChinese: ["丈夫"],
            acceptedEnglish: ["husband"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I like dogs, but my husband does not.",
            translation: "我喜欢小狗，但我的丈夫不喜欢。"
        ),
        WordItem(
            english: "married",
            chinese: "已婚的；有配偶的",
            acceptedChinese: ["已婚的；有配偶的", "已婚的", "有配偶的"],
            acceptedEnglish: ["married"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "My friends got married yesterday.",
            translation: "我的朋友昨天结婚了。"
        ),
        WordItem(
            english: "nephew",
            chinese: "侄子；外甥",
            acceptedChinese: ["侄子；外甥", "侄子", "外甥"],
            acceptedEnglish: ["nephew"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is not my son, but my nephew.",
            translation: "他不是我儿子，是我侄子。"
        ),
        WordItem(
            english: "niece",
            chinese: "侄女；外甥女",
            acceptedChinese: ["侄女；外甥女", "侄女", "外甥女"],
            acceptedEnglish: ["niece"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "That beautiful girl is my niece.",
            translation: "那个漂亮的女孩是我侄女。"
        ),
        WordItem(
            english: "parent",
            chinese: "父亲；母亲",
            acceptedChinese: ["父亲；母亲", "父亲", "母亲"],
            acceptedEnglish: ["parent"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My parents and I are going to take a trip around the world.",
            translation: "我要和父母环球旅行了。"
        ),
        WordItem(
            english: "single",
            chinese: "未婚的；单身的",
            acceptedChinese: ["未婚的；单身的", "未婚的", "单身的"],
            acceptedEnglish: ["single"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Are you married or single?",
            translation: "你已婚还是单身？"
        ),
        WordItem(
            english: "sister",
            chinese: "姐姐；妹妹",
            acceptedChinese: ["姐姐；妹妹", "姐姐", "妹妹"],
            acceptedEnglish: ["sister"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Is your sister at school now?",
            translation: "你的姐姐现在在上学吗？"
        ),
        WordItem(
            english: "sister-in-law",
            chinese: "姑子；姨子；嫂子；弟媳；妯娌",
            acceptedChinese: ["姑子；姨子；嫂子；弟媳；妯娌", "姑子", "姨子", "嫂子", "弟媳", "妯娌"],
            acceptedEnglish: ["sister-in-law"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I had never thought of my sister-in-law could be so powerful.",
            translation: "我从未料到我的嫂子这么强大。"
        ),
        WordItem(
            english: "son",
            chinese: "儿子",
            acceptedChinese: ["儿子"],
            acceptedEnglish: ["son"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My son is sitting in the sun.",
            translation: "我的儿子在晒太阳。"
        ),
        WordItem(
            english: "uncle",
            chinese: "伯父；叔父；舅父；姑丈；姨丈",
            acceptedChinese: ["伯父；叔父；舅父；姑丈；姨丈", "伯父", "叔父", "舅父", "姑丈", "姨丈"],
            acceptedEnglish: ["uncle"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I want to buy a gift for my uncle and aunt.",
            translation: "我想送我的叔叔和叔母一份礼物。"
        ),
        WordItem(
            english: "Facebook",
            chinese: "脸谱网",
            acceptedChinese: ["脸谱网"],
            acceptedEnglish: ["facebook"],
            phonetic: "",
            partOfSpeech: "",
            example: "I have never used Facebook but heard it a lot.",
            translation: "我从没用过脸谱网，但常人听人说起。"
        ),
        WordItem(
            english: "album",
            chinese: "相册；唱片",
            acceptedChinese: ["相册；唱片", "相册", "唱片"],
            acceptedEnglish: ["album"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Can I take a look at the album of your family?",
            translation: "我能看一看你家的相册吗？"
        ),
        WordItem(
            english: "cute",
            chinese: "漂亮的；娇小可爱的",
            acceptedChinese: ["漂亮的；娇小可爱的", "漂亮的", "娇小可爱的"],
            acceptedEnglish: ["cute"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The baby is very cute. I want to kiss him.",
            translation: "宝宝真可爱。我想亲亲他。"
        ),
        WordItem(
            english: "Turkish",
            chinese: "土耳其的；土耳其人的",
            acceptedChinese: ["土耳其的；土耳其人的", "土耳其的", "土耳其人的"],
            acceptedEnglish: ["turkish"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I’d like to drink a cup of Turkish coffee.",
            translation: "我要一杯土耳其咖啡。"
        ),
        WordItem(
            english: "celebrate",
            chinese: "庆祝",
            acceptedChinese: ["庆祝"],
            acceptedEnglish: ["celebrate"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I celebrate my birthday every year.",
            translation: "每年我都要庆祝生日。"
        ),
        WordItem(
            english: "bride",
            chinese: "新娘",
            acceptedChinese: ["新娘"],
            acceptedEnglish: ["bride"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "All guests brought nice gifts for the bride and groom.",
            translation: "客人们都为新郎新娘带来了礼物。"
        ),
        WordItem(
            english: "honeymoon",
            chinese: "蜜月",
            acceptedChinese: ["蜜月"],
            acceptedEnglish: ["honeymoon"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We’ll have a honeymoon next month.",
            translation: "下个月我们要去度蜜月。"
        ),
        WordItem(
            english: "length",
            chinese: "时间长度；长度",
            acceptedChinese: ["时间长度；长度", "时间长度", "长度"],
            acceptedEnglish: ["length"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The length of the table doesn’t fit into the room.",
            translation: "桌子的长度和房间不搭。"
        ),
        WordItem(
            english: "mead",
            chinese: "蜂蜜酒",
            acceptedChinese: ["蜂蜜酒"],
            acceptedEnglish: ["mead"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He gave me a cup of mead.",
            translation: "他给了我一杯蜂蜜酒。"
        ),
        WordItem(
            english: "newlywed",
            chinese: "新婚的",
            acceptedChinese: ["新婚的"],
            acceptedEnglish: ["newlywed"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "All right, the next song goes out to our newlywed couple.",
            translation: "好了，下面一首歌献给新婚夫妻。"
        ),
        WordItem(
            english: "romantic",
            chinese: "浪漫的",
            acceptedChinese: ["浪漫的"],
            acceptedEnglish: ["romantic"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Titanic is a famous romantic movie.",
            translation: "《泰坦尼克号》是部著名的浪漫电影。"
        ),
        WordItem(
            english: "tradition",
            chinese: "传统",
            acceptedChinese: ["传统"],
            acceptedEnglish: ["tradition"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "By tradition, it’s the bride’s parents who pay for the wedding.",
            translation: "按照传统，新娘的父母出钱办婚礼。"
        ),
        WordItem(
            english: "wedding",
            chinese: "婚礼",
            acceptedChinese: ["婚礼"],
            acceptedEnglish: ["wedding"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is busy planning his daughter’s wedding.",
            translation: "他正忙着筹措女儿的婚礼。"
        ),
        WordItem(
            english: "be famous for",
            chinese: "因……而闻名",
            acceptedChinese: ["因……而闻名"],
            acceptedEnglish: ["be famous for"],
            phonetic: "",
            partOfSpeech: "",
            example: "France is famous for its wine.",
            translation: "法国因葡萄酒而著名。"
        ),
        WordItem(
            english: "be known as",
            chinese: "被称为",
            acceptedChinese: ["被称为"],
            acceptedEnglish: ["be known as"],
            phonetic: "",
            partOfSpeech: "",
            example: "She is best known as an actress.",
            translation: "她是位著名演员。"
        ),
        WordItem(
            english: "be made from",
            chinese: "由……制成",
            acceptedChinese: ["由……制成"],
            acceptedEnglish: ["be made from"],
            phonetic: "",
            partOfSpeech: "",
            example: "Most paper is made from wood.",
            translation: "多数纸都是木头做的。"
        ),
        WordItem(
            english: "millions of",
            chinese: "大量的；无数的",
            acceptedChinese: ["大量的；无数的", "大量的", "无数的"],
            acceptedEnglish: ["millions of"],
            phonetic: "",
            partOfSpeech: "",
            example: "There are millions of people in the city.",
            translation: "城中有数百万人口。"
        ),
    ]

    private static let base2Unit2: [WordItem] = [
        WordItem(
            english: "blouse",
            chinese: "女衬衫",
            acceptedChinese: ["女衬衫"],
            acceptedEnglish: ["blouse"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Do you like the blouse in this color?",
            translation: "你喜欢这个颜色的衬衫吗？"
        ),
        WordItem(
            english: "dress",
            chinese: "连衣裙",
            acceptedChinese: ["连衣裙"],
            acceptedEnglish: ["dress"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She was wearing a black dress.",
            translation: "她穿了一件黑色的连衣裙。"
        ),
        WordItem(
            english: "jeans",
            chinese: "牛仔裤",
            acceptedChinese: ["牛仔裤"],
            acceptedEnglish: ["jeans"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He was wearing blue jeans and checked shirt.",
            translation: "他穿着蓝色的牛仔裤和方格衬衫。"
        ),
        WordItem(
            english: "perfect",
            chinese: "完美的；最佳的",
            acceptedChinese: ["完美的；最佳的", "完美的", "最佳的"],
            acceptedEnglish: ["perfect"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "His English was perfect.",
            translation: "他的英语很地道。"
        ),
        WordItem(
            english: "section",
            chinese: "部分",
            acceptedChinese: ["部分"],
            acceptedEnglish: ["section"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Would you mind sitting in the smoking section?",
            translation: "你介意坐在吸烟区吗？"
        ),
        WordItem(
            english: "shirt",
            chinese: "（男式）衬衫",
            acceptedChinese: ["衬衫", "（男式）衬衫"],
            acceptedEnglish: ["shirt"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The water had soaked his jacket and shirt.",
            translation: "他的夹克和衬衫都浸湿了。"
        ),
        WordItem(
            english: "sign",
            chinese: "标牌；标志",
            acceptedChinese: ["标牌；标志", "标牌", "标志"],
            acceptedEnglish: ["sign"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This is a no swimming sign.",
            translation: "这是禁止游泳的告示牌。"
        ),
        WordItem(
            english: "size",
            chinese: "尺码；大小；规模",
            acceptedChinese: ["尺码；大小；规模", "尺码", "大小", "规模"],
            acceptedEnglish: ["size"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "John’s house is about the same size as ours.",
            translation: "约翰的房子和我们的差不多大。"
        ),
        WordItem(
            english: "sweater",
            chinese: "毛线衫；针织衫",
            acceptedChinese: ["毛线衫；针织衫", "毛线衫", "针织衫"],
            acceptedEnglish: ["sweater"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Wearing a sweater will keep us warm.",
            translation: "穿件毛衣可以保暖。"
        ),
        WordItem(
            english: "tie",
            chinese: "领带",
            acceptedChinese: ["领带"],
            acceptedEnglish: ["tie"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This tie is a gift by his wife.",
            translation: "这条领带是他老婆送的。"
        ),
        WordItem(
            english: "expensive",
            chinese: "昂贵的；花钱多的",
            acceptedChinese: ["昂贵的；花钱多的", "昂贵的", "花钱多的"],
            acceptedEnglish: ["expensive"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Do not touch my expensive tools!",
            translation: "别碰我那些贵的工具！"
        ),
        WordItem(
            english: "extra",
            chinese: "额外的；另外的",
            acceptedChinese: ["额外的；另外的", "额外的", "另外的"],
            acceptedEnglish: ["extra"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "We need an extra chair at the table.",
            translation: "我们要在桌子旁边再加个椅子。"
        ),
        WordItem(
            english: "show-off",
            chinese: "爱卖弄的人",
            acceptedChinese: ["爱卖弄的人"],
            acceptedEnglish: ["show-off"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We all knew him as a big show-off.",
            translation: "我们都知道他爱卖弄。"
        ),
        WordItem(
            english: "put away",
            chinese: "把……收拾起来",
            acceptedChinese: ["把……收拾起来"],
            acceptedEnglish: ["put away"],
            phonetic: "",
            partOfSpeech: "",
            example: "He put away his clothes.",
            translation: "他收起了他的衣服。"
        ),
        WordItem(
            english: "brand",
            chinese: "品牌；商标",
            acceptedChinese: ["品牌；商标", "品牌", "商标"],
            acceptedEnglish: ["brand"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This is a very good brand.",
            translation: "这个品牌非常棒。"
        ),
        WordItem(
            english: "comfortable",
            chinese: "舒适的；放松的",
            acceptedChinese: ["舒适的；放松的", "舒适的", "放松的"],
            acceptedEnglish: ["comfortable"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "A home should be comfortable.",
            translation: "家应该是舒适的。"
        ),
        WordItem(
            english: "designer",
            chinese: "设计师；设计者",
            acceptedChinese: ["设计师；设计者", "设计师", "设计者"],
            acceptedEnglish: ["designer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is a fashion designer.",
            translation: "他是个时尚设计师。"
        ),
        WordItem(
            english: "jewelry",
            chinese: "珠宝；首饰",
            acceptedChinese: ["珠宝；首饰", "珠宝", "首饰"],
            acceptedEnglish: ["jewelry"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She wears a lot of jewelry.",
            translation: "她戴了很多首饰。"
        ),
        WordItem(
            english: "outfit",
            chinese: "全套服装",
            acceptedChinese: ["全套服装"],
            acceptedEnglish: ["outfit"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Jenney bought a new outfit for her daughter’s wedding.",
            translation: "珍妮为了参加女儿的婚礼新买了一套衣服。"
        ),
        WordItem(
            english: "perfume",
            chinese: "香水；香味",
            acceptedChinese: ["香水；香味", "香水", "香味"],
            acceptedEnglish: ["perfume"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She was wearing the perfume that he had bought her.",
            translation: "她用的是他之前送的香水。"
        ),
        WordItem(
            english: "popular",
            chinese: "流行的；受欢迎的",
            acceptedChinese: ["流行的；受欢迎的", "流行的", "受欢迎的"],
            acceptedEnglish: ["popular"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The song has become very popular.",
            translation: "这首歌现在很流行。"
        ),
        WordItem(
            english: "sporty",
            chinese: "（ 衣服）漂亮的，花哨的",
            acceptedChinese: ["漂亮的，花哨的", "漂亮的", "花哨的", "（ 衣服）漂亮的，花哨的"],
            acceptedEnglish: ["sporty"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He’s partial to sporty women with blue eyes.",
            translation: "他偏爱蓝眼睛的漂亮姑娘。"
        ),
        WordItem(
            english: "sew",
            chinese: "缝；缝纫",
            acceptedChinese: ["缝；缝纫", "缝", "缝纫"],
            acceptedEnglish: ["sew"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I had plenty of space to sew.",
            translation: "我有足够的空间来缝纫。"
        ),
        WordItem(
            english: "worth",
            chinese: "值……钱",
            acceptedChinese: ["值……钱"],
            acceptedEnglish: ["worth"],
            phonetic: "",
            partOfSpeech: "prep.",
            example: "She needs to regain a sense of her own worth.",
            translation: "她需要重新认识自己的价值。"
        ),
        WordItem(
            english: "style icon",
            chinese: "时尚偶像",
            acceptedChinese: ["时尚偶像"],
            acceptedEnglish: ["style icon"],
            phonetic: "",
            partOfSpeech: "",
            example: "She became a style icon.",
            translation: "她成为了时尚偶像。"
        ),
    ]

    private static let base2Unit3: [WordItem] = [
        WordItem(
            english: "cake",
            chinese: "蛋糕",
            acceptedChinese: ["蛋糕"],
            acceptedEnglish: ["cake"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My friend bought a piece of cake for me on my birthday.",
            translation: "朋友在我生日那天为我买了一块蛋糕。"
        ),
        WordItem(
            english: "cappuccino",
            chinese: "卡布奇诺咖啡",
            acceptedChinese: ["卡布奇诺咖啡"],
            acceptedEnglish: ["cappuccino"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "You said you made a good cappuccino.",
            translation: "你刚说你做了一杯美味的卡布奇诺咖啡。"
        ),
        WordItem(
            english: "cheese",
            chinese: "干酪；奶酪",
            acceptedChinese: ["干酪；奶酪", "干酪", "奶酪"],
            acceptedEnglish: ["cheese"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Have you got any cheese I can have with this bread?",
            translation: "你有可以配这块面包一起吃的奶酪吗？"
        ),
        WordItem(
            english: "fattening",
            chinese: "使人发胖的",
            acceptedChinese: ["使人发胖的"],
            acceptedEnglish: ["fattening"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Fats are the most fattening foods of all.",
            translation: "脂肪是最能使人发胖的食物。"
        ),
        WordItem(
            english: "fruit",
            chinese: "水果",
            acceptedChinese: ["水果"],
            acceptedEnglish: ["fruit"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Try to eat plenty of fresh fruit.",
            translation: "尽量多吃些新鲜水果。"
        ),
        WordItem(
            english: "latte",
            chinese: "牛奶咖啡；拿铁咖啡",
            acceptedChinese: ["牛奶咖啡；拿铁咖啡", "牛奶咖啡", "拿铁咖啡"],
            acceptedEnglish: ["latte"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Waiter, we ordered a latte.",
            translation: "服务员，我们点了一杯拿铁 。"
        ),
        WordItem(
            english: "omelet",
            chinese: "煎蛋卷",
            acceptedChinese: ["煎蛋卷"],
            acceptedEnglish: ["omelet"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "You have to put in more oil when making an omelet.",
            translation: "你做煎蛋卷时必须多放点油。"
        ),
        WordItem(
            english: "pizza",
            chinese: "比萨饼",
            acceptedChinese: ["比萨饼"],
            acceptedEnglish: ["pizza"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "We went for a pizza together at lunch-time.",
            translation: "午餐时我们一起去吃了比萨。"
        ),
        WordItem(
            english: "pudding",
            chinese: "布丁（西餐中一种松软的甜点）",
            acceptedChinese: ["布丁", "布丁（西餐中一种松软的甜点）"],
            acceptedEnglish: ["pudding"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Pudding is a thick sweet creamy dish.",
            translation: "布丁是一种厚奶油状的甜食。"
        ),
        WordItem(
            english: "refrigerator",
            chinese: "冰箱",
            acceptedChinese: ["冰箱"],
            acceptedEnglish: ["refrigerator"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He went to the refrigerator and took out a bottle of wine.",
            translation: "他走到冰箱那儿取出一瓶红酒。"
        ),
        WordItem(
            english: "toast",
            chinese: "烤面包（片）；吐司",
            acceptedChinese: ["烤面包；吐司", "烤面包", "吐司", "烤面包（片）；吐司"],
            acceptedEnglish: ["toast"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I had a piece of toast for breakfast.",
            translation: "我早餐吃了一片吐司。"
        ),
        WordItem(
            english: "blow out",
            chinese: "吹灭（火焰等）",
            acceptedChinese: ["吹灭", "吹灭（火焰等）"],
            acceptedEnglish: ["blow out"],
            phonetic: "",
            partOfSpeech: "",
            example: "The little girl made a wish and blew out the candles.",
            translation: "小姑娘许了个愿，然后吹灭了蜡烛。"
        ),
        WordItem(
            english: "potato chips",
            chinese: "薯片",
            acceptedChinese: ["薯片"],
            acceptedEnglish: ["potato chips"],
            phonetic: "",
            partOfSpeech: "",
            example: "We ate a lot of potato chips and drank a lot of coke.",
            translation: "我们吃了很多薯片，喝了很多可乐。"
        ),
        WordItem(
            english: "bacon",
            chinese: "咸猪肉；熏猪肉",
            acceptedChinese: ["咸猪肉；熏猪肉", "咸猪肉", "熏猪肉"],
            acceptedEnglish: ["bacon"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is frying the bacon.",
            translation: "他在煎培根。"
        ),
        WordItem(
            english: "basically",
            chinese: "基本上；本质上",
            acceptedChinese: ["基本上；本质上", "基本上", "本质上"],
            acceptedEnglish: ["basically"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "Basically, you’ve got two choices.",
            translation: "基本上，你有两个选择。"
        ),
        WordItem(
            english: "beat",
            chinese: "搅拌；打（鼓）",
            acceptedChinese: ["搅拌；打", "搅拌", "打", "搅拌；打（鼓）"],
            acceptedEnglish: ["beat"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Beat the eggs and then add the milk.",
            translation: "搅拌鸡蛋，然后加入牛奶。"
        ),
        WordItem(
            english: "besides",
            chinese: "除了……之外",
            acceptedChinese: ["除了……之外"],
            acceptedEnglish: ["besides"],
            phonetic: "",
            partOfSpeech: "prep.",
            example: "People choose jobs for other reasons besides money.",
            translation: "人们择业时除了钱之外还有别的考虑。"
        ),
        WordItem(
            english: "grated",
            chinese: "磨碎的",
            acceptedChinese: ["磨碎的"],
            acceptedEnglish: ["grated"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Add the grated cheese to the sauce.",
            translation: "在酱里加入奶酪碎。"
        ),
        WordItem(
            english: "pepper",
            chinese: "胡椒粉；甜椒",
            acceptedChinese: ["胡椒粉；甜椒", "胡椒粉", "甜椒"],
            acceptedEnglish: ["pepper"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Please pass me the salt and pepper.",
            translation: "请把盐和胡椒粉递给我。"
        ),
        WordItem(
            english: "pour",
            chinese: "倒；灌",
            acceptedChinese: ["倒；灌", "倒", "灌"],
            acceptedEnglish: ["pour"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "She asked me to pour her a cup of coffee.",
            translation: "她叫我给她倒杯咖啡。"
        ),
        WordItem(
            english: "Don’t bother.",
            chinese: "不要麻烦了。",
            acceptedChinese: ["不要麻烦了。"],
            acceptedEnglish: ["don’t bother.", "don’t bother", "don't bother."],
            phonetic: "",
            partOfSpeech: "",
            example: "Don’t bother if it’s too much trouble.",
            translation: "要是太麻烦就不用费神了。"
        ),
        WordItem(
            english: "give sb. a hand",
            chinese: "帮助某人",
            acceptedChinese: ["帮助某人"],
            acceptedEnglish: ["give sb. a hand"],
            phonetic: "",
            partOfSpeech: "",
            example: "If you are in trouble, I will give you a hand.",
            translation: "如果你有麻烦，我会帮你的。"
        ),
        WordItem(
            english: "café",
            chinese: "咖啡馆",
            acceptedChinese: ["咖啡馆"],
            acceptedEnglish: ["café"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The food is so bad in the school café.",
            translation: "学校咖啡馆里的东西真难吃。"
        ),
        WordItem(
            english: "farl",
            chinese: "（通常为三角形的）土豆（或苏打）面包",
            acceptedChinese: ["土豆面包", "（通常为三角形的）土豆（或苏打）面包"],
            acceptedEnglish: ["farl"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Potato farl is a kind of bread.",
            translation: "土豆面包是一种面包。"
        ),
        WordItem(
            english: "mug",
            chinese: "马克杯",
            acceptedChinese: ["马克杯"],
            acceptedEnglish: ["mug"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This coffee mug is so pretty and I want to buy it.",
            translation: "这个咖啡杯真好看，我想买了它。"
        ),
        WordItem(
            english: "mushroom",
            chinese: "蘑菇",
            acceptedChinese: ["蘑菇"],
            acceptedEnglish: ["mushroom"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Those are wild mushrooms.",
            translation: "那些是野生蘑菇。"
        ),
        WordItem(
            english: "paste",
            chinese: "糊状物；膏",
            acceptedChinese: ["糊状物；膏", "糊状物", "膏"],
            acceptedEnglish: ["paste"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Mix the powder with enough water to make a smooth paste.",
            translation: "把粉末和足够的水混合调成均匀的糊状。"
        ),
        WordItem(
            english: "seaweed",
            chinese: "海藻；海草",
            acceptedChinese: ["海藻；海草", "海藻", "海草"],
            acceptedEnglish: ["seaweed"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Seaweed is a kind of plant that grows in the sea.",
            translation: "海藻是一种长在海里的植物。"
        ),
        WordItem(
            english: "sausage",
            chinese: "香肠；腊肠",
            acceptedChinese: ["香肠；腊肠", "香肠", "腊肠"],
            acceptedEnglish: ["sausage"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Sausage is one of my favorite food.",
            translation: "香肠是我最喜欢的食物之一。"
        ),
        WordItem(
            english: "laver bread",
            chinese: "紫菜煎饼",
            acceptedChinese: ["紫菜煎饼"],
            acceptedEnglish: ["laver bread"],
            phonetic: "",
            partOfSpeech: "",
            example: "Do you like laver bread?",
            translation: "你喜欢紫菜煎饼吗？"
        ),
    ]

    private static let base2Unit4: [WordItem] = [
        WordItem(
            english: "apartment",
            chinese: "公寓套房",
            acceptedChinese: ["公寓套房"],
            acceptedEnglish: ["apartment"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She lives in a small apartment.",
            translation: "她住在一套小公寓里。"
        ),
        WordItem(
            english: "appointment",
            chinese: "约定；预约",
            acceptedChinese: ["约定；预约", "约定", "预约"],
            acceptedEnglish: ["appointment"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I hate to rush you but I have another appointment later on.",
            translation: "我不想催你，但是我待会儿还有个预约。"
        ),
        WordItem(
            english: "available",
            chinese: "可获得的；现成的",
            acceptedChinese: ["可获得的；现成的", "可获得的", "现成的"],
            acceptedEnglish: ["available"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "This is the only available room.",
            translation: "这是唯一的一间空房。"
        ),
        WordItem(
            english: "hairdresser",
            chinese: "理发师",
            acceptedChinese: ["理发师"],
            acceptedEnglish: ["hairdresser"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I have an appointment with my hairdresser today.",
            translation: "今天我约了我的理发师。"
        ),
        WordItem(
            english: "include",
            chinese: "包含；包括",
            acceptedChinese: ["包含；包括", "包含", "包括"],
            acceptedEnglish: ["include"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Does the price include postage?",
            translation: "这个价格包含邮费吗？"
        ),
        WordItem(
            english: "parking",
            chinese: "停车；泊车",
            acceptedChinese: ["停车；泊车", "停车", "泊车"],
            acceptedEnglish: ["parking"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I knew I’d never find a parking space in the square.",
            translation: "我就知道在这个广场我永远找不到停车位。"
        ),
        WordItem(
            english: "pet",
            chinese: "宠物",
            acceptedChinese: ["宠物"],
            acceptedEnglish: ["pet"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "They would sell the meat off as pet food.",
            translation: "他们将把这些肉当作宠物食品售出。"
        ),
        WordItem(
            english: "rent",
            chinese: "（房屋、办公室等的）租金",
            acceptedChinese: ["租金", "（房屋、办公室等的）租金"],
            acceptedEnglish: ["rent"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I pay the rent at the beginning of every month.",
            translation: "我每个月月初交房租。"
        ),
        WordItem(
            english: "utilities",
            chinese: "（煤气、水、电等的）公共服务",
            acceptedChinese: ["公共服务", "（煤气、水、电等的）公共服务"],
            acceptedEnglish: ["utilities"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Does your rent include utilities?",
            translation: "你的房租包含公共服务费吗？"
        ),
        WordItem(
            english: "view",
            chinese: "景色；（一次）观看",
            acceptedChinese: ["景色；观看", "景色", "观看", "景色；（一次）观看"],
            acceptedEnglish: ["view"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "That huge building spoils the view.",
            translation: "那座巨大的建筑物破坏了风景。"
        ),
        WordItem(
            english: "electricity",
            chinese: "电",
            acceptedChinese: ["电"],
            acceptedEnglish: ["electricity"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This machine goes by electricity.",
            translation: "这台机器靠电驱动。"
        ),
        WordItem(
            english: "highway",
            chinese: "公路",
            acceptedChinese: ["公路"],
            acceptedEnglish: ["highway"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The city had neither traffic light nor highway.",
            translation: "这个城市以前既没有交通灯又没有公路。"
        ),
        WordItem(
            english: "kitchen",
            chinese: "厨房",
            acceptedChinese: ["厨房"],
            acceptedEnglish: ["kitchen"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There was a sound of loud voice from the kitchen.",
            translation: "厨房里传来很大的声响。"
        ),
        WordItem(
            english: "microwave",
            chinese: "微波炉",
            acceptedChinese: ["微波炉"],
            acceptedEnglish: ["microwave"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I’ll heat it up in the microwave.",
            translation: "我来把它在微波炉里热一热。"
        ),
        WordItem(
            english: "non-smoking",
            chinese: "禁止吸烟的；不吸烟的",
            acceptedChinese: ["禁止吸烟的；不吸烟的", "禁止吸烟的", "不吸烟的"],
            acceptedEnglish: ["non-smoking"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I always choose non-smoking restaurants.",
            translation: "我总去禁烟的餐馆。"
        ),
        WordItem(
            english: "pool",
            chinese: "水池",
            acceptedChinese: ["水池"],
            acceptedEnglish: ["pool"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She was standing by the pool, about to dive in.",
            translation: "她正站在水池旁，准备跳进去。"
        ),
        WordItem(
            english: "awesome",
            chinese: "惊人的；很好的",
            acceptedChinese: ["惊人的；很好的", "惊人的", "很好的"],
            acceptedEnglish: ["awesome"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Their last concert was really awesome.",
            translation: "他们上一场音乐会真棒。"
        ),
        WordItem(
            english: "balcony",
            chinese: "阳台",
            acceptedChinese: ["阳台"],
            acceptedEnglish: ["balcony"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "There are glass doors leading on to the balcony.",
            translation: "有几扇玻璃门通向这个阳台。"
        ),
        WordItem(
            english: "contact",
            chinese: "联系；联络",
            acceptedChinese: ["联系；联络", "联系", "联络"],
            acceptedEnglish: ["contact"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "He couldn’t be contacted by phone.",
            translation: "电话联系不上他。"
        ),
        WordItem(
            english: "neighborhood",
            chinese: "社区；四邻",
            acceptedChinese: ["社区；四邻", "社区", "四邻"],
            acceptedEnglish: ["neighborhood"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I can get some of my friends to go around the neighborhood.",
            translation: "我可以请一些朋友来社区转转。"
        ),
        WordItem(
            english: "railway",
            chinese: "铁路",
            acceptedChinese: ["铁路"],
            acceptedEnglish: ["railway"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Can you tell me how I can get to the railway station.",
            translation: "可以告诉我如何去火车站吗？"
        ),
        WordItem(
            english: "residential",
            chinese: "住宅区的；家庭的",
            acceptedChinese: ["住宅区的；家庭的", "住宅区的", "家庭的"],
            acceptedEnglish: ["residential"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I’m living in a quiet residential neighborhood.",
            translation: "我住在一个安静的住宅区。"
        ),
        WordItem(
            english: "dining room",
            chinese: "餐厅",
            acceptedChinese: ["餐厅"],
            acceptedEnglish: ["dining room"],
            phonetic: "",
            partOfSpeech: "",
            example: "I saw a refrigerator in the dining room.",
            translation: "在餐厅里我看到了一台冰箱。"
        ),
        WordItem(
            english: "pick up",
            chinese: "取走",
            acceptedChinese: ["取走"],
            acceptedEnglish: ["pick up"],
            phonetic: "",
            partOfSpeech: "",
            example: "I’ll pick my things up later.",
            translation: "我待会儿取走我的东西。"
        ),
        WordItem(
            english: "railway station",
            chinese: "火车站",
            acceptedChinese: ["火车站"],
            acceptedEnglish: ["railway station"],
            phonetic: "",
            partOfSpeech: "",
            example: "They have to arrive at the railway station at 5 o’clock.",
            translation: "他们必须5点钟赶到火车站。"
        ),
        WordItem(
            english: "square feet",
            chinese: "平方英尺",
            acceptedChinese: ["平方英尺"],
            acceptedEnglish: ["square feet"],
            phonetic: "",
            partOfSpeech: "",
            example: "The area of this restaurant is 3,400 square feet.",
            translation: "这家餐厅的面积是3400平方英尺。"
        ),
    ]

    private static let base2Unit5: [WordItem] = [
        WordItem(
            english: "bakery",
            chinese: "面包店；糕饼店",
            acceptedChinese: ["面包店；糕饼店", "面包店", "糕饼店"],
            acceptedEnglish: ["bakery"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I must go to the bakery and pick up some rolls and cake.",
            translation: "我得去面包店买点面包卷和蛋糕。"
        ),
        WordItem(
            english: "block",
            chinese: "街区；一块（石头、木头等）",
            acceptedChinese: ["街区；一块", "街区", "一块", "街区；一块（石头、木头等）"],
            acceptedEnglish: ["block"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The cinema is down the block.",
            translation: "电影院就在街区的那头。"
        ),
        WordItem(
            english: "bookstore",
            chinese: "书店",
            acceptedChinese: ["书店"],
            acceptedEnglish: ["bookstore"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He walked on alone to the bookstore.",
            translation: "他独自走进了那家书店。"
        ),
        WordItem(
            english: "complicated",
            chinese: "复杂的；难懂的",
            acceptedChinese: ["复杂的；难懂的", "复杂的", "难懂的"],
            acceptedEnglish: ["complicated"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Mental illness is a complicated subject.",
            translation: "精神疾病是一个非常复杂的课题。"
        ),
        WordItem(
            english: "diner",
            chinese: "小餐馆；小饭店",
            acceptedChinese: ["小餐馆；小饭店", "小餐馆", "小饭店"],
            acceptedEnglish: ["diner"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The diner over there is my favorite.",
            translation: "那边的小餐馆是我的最爱。"
        ),
        WordItem(
            english: "password",
            chinese: "密码；口令",
            acceptedChinese: ["密码；口令", "密码", "口令"],
            acceptedEnglish: ["password"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Never tell your password to others.",
            translation: "别把密码告诉别人。"
        ),
        WordItem(
            english: "recorder",
            chinese: "录音机",
            acceptedChinese: ["录音机"],
            acceptedEnglish: ["recorder"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This tape recorder is very reliable.",
            translation: "这台磁带录音机非常可靠。"
        ),
        WordItem(
            english: "straight",
            chinese: "笔直地；成直线地",
            acceptedChinese: ["笔直地；成直线地", "笔直地", "成直线地"],
            acceptedEnglish: ["straight"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "He was sitting very straight in his chair.",
            translation: "他在椅子上坐得笔直。"
        ),
        WordItem(
            english: "towards",
            chinese: "往；向；朝……方向",
            acceptedChinese: ["往；向；朝……方向", "往", "向", "朝……方向"],
            acceptedEnglish: ["towards"],
            phonetic: "",
            partOfSpeech: "prep.",
            example: "He was standing with his back towards me.",
            translation: "他背对我站着。"
        ),
        WordItem(
            english: "unlock",
            chinese: "打开（门或窗的锁）",
            acceptedChinese: ["打开", "打开（门或窗的锁）"],
            acceptedEnglish: ["unlock"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Leaving your car unlocked is just inviting trouble!",
            translation: "不锁车就走，等于在找麻烦。"
        ),
        WordItem(
            english: "in front of",
            chinese: "在……前面",
            acceptedChinese: ["在……前面"],
            acceptedEnglish: ["in front of"],
            phonetic: "",
            partOfSpeech: "",
            example: "The bus stops right in front of our house.",
            translation: "公交车正好在我家门前停下了。"
        ),
        WordItem(
            english: "next to",
            chinese: "紧挨着；紧靠着",
            acceptedChinese: ["紧挨着；紧靠着", "紧挨着", "紧靠着"],
            acceptedEnglish: ["next to"],
            phonetic: "",
            partOfSpeech: "",
            example: "Peter sat next to Paul on the sofa.",
            translation: "彼得挨着保罗坐在沙发上。"
        ),
        WordItem(
            english: "turn on",
            chinese: "打开（电灯、电视等）；启动（机器）",
            acceptedChinese: ["打开；启动", "打开", "启动", "打开（电灯、电视等）；启动（机器）"],
            acceptedEnglish: ["turn on"],
            phonetic: "",
            partOfSpeech: "",
            example: "She turned on the radio.",
            translation: "她打开了收音机。"
        ),
        WordItem(
            english: "explain",
            chinese: "解释",
            acceptedChinese: ["解释"],
            acceptedEnglish: ["explain"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Explain it properly in English, please.",
            translation: "请用英语正确解释一下。"
        ),
        WordItem(
            english: "lost",
            chinese: "迷路的；丢失的",
            acceptedChinese: ["迷路的；丢失的", "迷路的", "丢失的"],
            acceptedEnglish: ["lost"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "They looked everywhere for the lost child.",
            translation: "他们到处找丢失的孩子。"
        ),
        WordItem(
            english: "sense",
            chinese: "感觉；感观",
            acceptedChinese: ["感觉；感观", "感觉", "感观"],
            acceptedEnglish: ["sense"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I always had an odd sense of butterfly.",
            translation: "对于蝴蝶，我过去常有种奇怪的感觉。"
        ),
        WordItem(
            english: "on the corner",
            chinese: "在拐角处",
            acceptedChinese: ["在拐角处"],
            acceptedEnglish: ["on the corner"],
            phonetic: "",
            partOfSpeech: "",
            example: "There is a little shop on the corner that sells bread.",
            translation: "拐角处有一家小店卖面包。"
        ),
        WordItem(
            english: "on the left / right",
            chinese: "在左边 / 右边",
            acceptedChinese: ["在左边 / 右边", "在左边", "右边"],
            acceptedEnglish: ["on the left / right"],
            phonetic: "",
            partOfSpeech: "",
            example: "On the left you can see the palace.",
            translation: "在左边，你可以看到王宫。"
        ),
        WordItem(
            english: "sense of direction",
            chinese: "方向感",
            acceptedChinese: ["方向感"],
            acceptedEnglish: ["sense of direction"],
            phonetic: "",
            partOfSpeech: "",
            example: "I have a good sense of direction.",
            translation: "我方向感很强。"
        ),
        WordItem(
            english: "turn around",
            chinese: "转身",
            acceptedChinese: ["转身"],
            acceptedEnglish: ["turn around"],
            phonetic: "",
            partOfSpeech: "",
            example: "Turn around! You’re going the wrong way.",
            translation: "转回来，你走错路了。"
        ),
        WordItem(
            english: "chance",
            chinese: "机会；可能性",
            acceptedChinese: ["机会；可能性", "机会", "可能性"],
            acceptedEnglish: ["chance"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I didn’t give him a chance to say a word.",
            translation: "我没给他机会说话。"
        ),
        WordItem(
            english: "common",
            chinese: "常见的；普遍的",
            acceptedChinese: ["常见的；普遍的", "常见的", "普遍的"],
            acceptedEnglish: ["common"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Heart disease is one of the commonest causes of death.",
            translation: "心脏病是最常见的死因之一。"
        ),
        WordItem(
            english: "cooperate",
            chinese: "合作；协作",
            acceptedChinese: ["合作；协作", "合作", "协作"],
            acceptedEnglish: ["cooperate"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Let’s all cooperate to get the work done quickly.",
            translation: "让我们通力合作迅速完成这项工作。"
        ),
        WordItem(
            english: "especially",
            chinese: "特别；尤其",
            acceptedChinese: ["特别；尤其", "特别", "尤其"],
            acceptedEnglish: ["especially"],
            phonetic: "",
            partOfSpeech: "adv.",
            example: "I like to swim, especially in the sea.",
            translation: "我喜欢游泳，特别是在海里游。"
        ),
        WordItem(
            english: "evolve",
            chinese: "进化",
            acceptedChinese: ["进化"],
            acceptedEnglish: ["evolve"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Fish evolved from prehistoric sea creatures.",
            translation: "鱼是由史前的海洋生物进化而来的。"
        ),
        WordItem(
            english: "feature",
            chinese: "特征；特色；特点",
            acceptedChinese: ["特征；特色；特点", "特征", "特色", "特点"],
            acceptedEnglish: ["feature"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "An important feature of Van Gogh’s paintings is their bright colors.",
            translation: "亮色是梵高画作的一个重要特征。"
        ),
        WordItem(
            english: "gatherer",
            chinese: "收集者；采集者",
            acceptedChinese: ["收集者；采集者", "收集者", "采集者"],
            acceptedEnglish: ["gatherer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "They volunteer to be information gatherers.",
            translation: "他们自愿成为信息收集者。"
        ),
        WordItem(
            english: "hidden",
            chinese: "隐藏的",
            acceptedChinese: ["隐藏的"],
            acceptedEnglish: ["hidden"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "There are hidden dangers in this room, especially for children.",
            translation: "这个房间里有一些隐藏的危险，特别是对 孩子们。"
        ),
        WordItem(
            english: "human",
            chinese: "人类",
            acceptedChinese: ["人类"],
            acceptedEnglish: ["human"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "After all, we are human.",
            translation: "毕竟我们都是凡人。"
        ),
        WordItem(
            english: "landmark",
            chinese: "地标；陆标",
            acceptedChinese: ["地标；陆标", "地标", "陆标"],
            acceptedEnglish: ["landmark"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Are there any landmarks near your building？",
            translation: "你的楼附近是否有地标建筑？"
        ),
        WordItem(
            english: "object",
            chinese: "物体；实物",
            acceptedChinese: ["物体；实物", "物体", "实物"],
            acceptedEnglish: ["object"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "A small metal object is probably important for our machine.",
            translation: "一个小金属物件可能对我们的机器非常重要。"
        ),
        WordItem(
            english: "opposite",
            chinese: "相反的",
            acceptedChinese: ["相反的"],
            acceptedEnglish: ["opposite"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I sat opposite to him during the meal.",
            translation: "吃饭时，我一直坐在他对面。"
        ),
        WordItem(
            english: "recent",
            chinese: "最近的；近来的",
            acceptedChinese: ["最近的；近来的", "最近的", "近来的"],
            acceptedEnglish: ["recent"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "She has read a lot of books in recent years.",
            translation: "近几年她读了很多本书。"
        ),
        WordItem(
            english: "sex",
            chinese: "性别",
            acceptedChinese: ["性别"],
            acceptedEnglish: ["sex"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Put your name and sex at the top of the form.",
            translation: "在表格的上端填上你的姓名和性别。"
        ),
        WordItem(
            english: "be better at",
            chinese: "更擅长",
            acceptedChinese: ["更擅长"],
            acceptedEnglish: ["be better at"],
            phonetic: "",
            partOfSpeech: "",
            example: "Women may be better at shopping.",
            translation: "女人也许更擅长购物。"
        ),
        WordItem(
            english: "be likely to",
            chinese: "可能",
            acceptedChinese: ["可能"],
            acceptedEnglish: ["be likely to"],
            phonetic: "",
            partOfSpeech: "",
            example: "It’s likely to rain.",
            translation: "可能要下雨了。"
        ),
        WordItem(
            english: "have something to do with",
            chinese: "与……有关系",
            acceptedChinese: ["与……有关系"],
            acceptedEnglish: ["have something to do with"],
            phonetic: "",
            partOfSpeech: "",
            example: "Jack must have nothing to do with this accident.",
            translation: "杰克应该跟这次事故无关。"
        ),
        WordItem(
            english: "lead to",
            chinese: "导致",
            acceptedChinese: ["导致"],
            acceptedEnglish: ["lead to"],
            phonetic: "",
            partOfSpeech: "",
            example: "A degree in English could lead to a career in journalism.",
            translation: "一个英语专业的学位可能让你有机会从事 新闻工作。"
        ),
        WordItem(
            english: "on the other hand",
            chinese: "另一方面",
            acceptedChinese: ["另一方面"],
            acceptedEnglish: ["on the other hand"],
            phonetic: "",
            partOfSpeech: "",
            example: "I’d like to eat out, but on the other hand, I should be trying to save money.",
            translation: "我想出去吃饭，但另一方面我又该省钱。"
        ),
    ]

    private static let base2Unit6: [WordItem] = [
        WordItem(
            english: "ache",
            chinese: "疼痛",
            acceptedChinese: ["疼痛"],
            acceptedEnglish: ["ache"],
            phonetic: "",
            partOfSpeech: "n.&v.",
            example: "It was only a tummy ache.",
            translation: "仅仅是肚子有点痛。"
        ),
        WordItem(
            english: "cough",
            chinese: "咳嗽",
            acceptedChinese: ["咳嗽"],
            acceptedEnglish: ["cough"],
            phonetic: "",
            partOfSpeech: "n.&v.",
            example: "I recommend these pills for your cough.",
            translation: "我推荐你用这些药治你的咳嗽。"
        ),
        WordItem(
            english: "dizzy",
            chinese: "头晕的；眩晕的",
            acceptedChinese: ["头晕的；眩晕的", "头晕的", "眩晕的"],
            acceptedEnglish: ["dizzy"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "She felt a little dizzy.",
            translation: "她感到有点头晕。"
        ),
        WordItem(
            english: "Fahrenheit",
            chinese: "华氏温度",
            acceptedChinese: ["华氏温度"],
            acceptedEnglish: ["fahrenheit"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The thermometer stood at 70 Fahrenheit.",
            translation: "温度计显示华氏70度。"
        ),
        WordItem(
            english: "fever",
            chinese: "发烧；发热",
            acceptedChinese: ["发烧；发热", "发烧", "发热"],
            acceptedEnglish: ["fever"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He went to see a doctor at the onset of a fever.",
            translation: "他开始发烧时便去看医生了。"
        ),
        WordItem(
            english: "infection",
            chinese: "感染；传染",
            acceptedChinese: ["感染；传染", "感染", "传染"],
            acceptedEnglish: ["infection"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He suffered from a lung infection.",
            translation: "他的肺部感染了。"
        ),
        WordItem(
            english: "itchy",
            chinese: "发痒的",
            acceptedChinese: ["发痒的"],
            acceptedEnglish: ["itchy"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I can’t reach the itchy place on my back.",
            translation: "我挠不到背上痒的部位。"
        ),
        WordItem(
            english: "painkiller",
            chinese: "止痛药",
            acceptedChinese: ["止痛药"],
            acceptedEnglish: ["painkiller"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The painkiller is over there.",
            translation: "止痛药在那里。"
        ),
        WordItem(
            english: "spin",
            chinese: "旋转",
            acceptedChinese: ["旋转"],
            acceptedEnglish: ["spin"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "The boat started to spin around in the water.",
            translation: "船开始在水中打转。"
        ),
        WordItem(
            english: "thermometer",
            chinese: "温度计",
            acceptedChinese: ["温度计"],
            acceptedEnglish: ["thermometer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "If you are right, the temperature in the thermometer will start to rise.",
            translation: "如果你是正确的，这支温度计的温度将 会开始升高。"
        ),
        WordItem(
            english: "throat",
            chinese: "喉咙；咽喉",
            acceptedChinese: ["喉咙；咽喉", "喉咙", "咽喉"],
            acceptedEnglish: ["throat"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She had got a bone stuck in her throat.",
            translation: "她的喉咙里卡住了一根骨头．"
        ),
        WordItem(
            english: "vomit",
            chinese: "呕吐；吐出",
            acceptedChinese: ["呕吐；吐出", "呕吐", "吐出"],
            acceptedEnglish: ["vomit"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "He vomited all the food he had eaten.",
            translation: "他把他吃的食物全都呕吐出来了。"
        ),
        WordItem(
            english: "acetaminophen",
            chinese: "醋氨酚",
            acceptedChinese: ["醋氨酚"],
            acceptedEnglish: ["acetaminophen"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Acetaminophen is a kind of painkiller.",
            translation: "醋氨酚是一种止疼药。"
        ),
        WordItem(
            english: "couch",
            chinese: "沙发",
            acceptedChinese: ["沙发"],
            acceptedEnglish: ["couch"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He was lying prone on the couch, fast asleep.",
            translation: "他趴在沙发上, 很快就睡着了。"
        ),
        WordItem(
            english: "elbow",
            chinese: "肘部",
            acceptedChinese: ["肘部"],
            acceptedEnglish: ["elbow"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "When you are sitting, keep your elbow on the arm rest.",
            translation: "坐着的时侯，把胳膊肘靠在扶手上。"
        ),
        WordItem(
            english: "knee",
            chinese: "膝盖",
            acceptedChinese: ["膝盖"],
            acceptedEnglish: ["knee"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Cold weather sharpens the pain in my knee.",
            translation: "寒冷加剧了我膝盖的疼痛。"
        ),
        WordItem(
            english: "in good hands",
            chinese: "受到良好的照顾",
            acceptedChinese: ["受到良好的照顾"],
            acceptedEnglish: ["in good hands"],
            phonetic: "",
            partOfSpeech: "",
            example: "The child is in good hands.",
            translation: "这孩子有人妥善照管。"
        ),
        WordItem(
            english: "antibiotic",
            chinese: "抗生素",
            acceptedChinese: ["抗生素"],
            acceptedEnglish: ["antibiotic"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Antibiotic can be used against infection.",
            translation: "抗菌素可以用来防止感染。"
        ),
        WordItem(
            english: "basin",
            chinese: "盆",
            acceptedChinese: ["盆"],
            acceptedEnglish: ["basin"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Use the basin over there, please.",
            translation: "请用那边的盆吧。"
        ),
        WordItem(
            english: "blocked",
            chinese: "堵塞的；堵住的",
            acceptedChinese: ["堵塞的；堵住的", "堵塞的", "堵住的"],
            acceptedEnglish: ["blocked"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Our car get blocked in and we can’t leave for ages.",
            translation: "我们的车被堵在里面，要等很久才能走。"
        ),
        WordItem(
            english: "boost",
            chinese: "帮助；激励",
            acceptedChinese: ["帮助；激励", "帮助", "激励"],
            acceptedEnglish: ["boost"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It would get the economy going and give us the boost that we need.",
            translation: "这会推动经济发展并带来我们所需要的推动力。"
        ),
        WordItem(
            english: "breathe",
            chinese: "呼吸",
            acceptedChinese: ["呼吸"],
            acceptedEnglish: ["breathe"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Relax and breathe deeply.",
            translation: "放松，深呼吸。"
        ),
        WordItem(
            english: "cleanse",
            chinese: "使清洁；清洗",
            acceptedChinese: ["使清洁；清洗", "使清洁", "清洗"],
            acceptedEnglish: ["cleanse"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Catherine demonstrated the proper way to cleanse the face.",
            translation: "凯瑟琳演示了洁面的正确方法。"
        ),
        WordItem(
            english: "combination",
            chinese: "混合物",
            acceptedChinese: ["混合物"],
            acceptedEnglish: ["combination"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It’s a winning combination that no competitor has yet been able to challenge.",
            translation: "这是一个必胜的组合，所向无敌。"
        ),
        WordItem(
            english: "cure",
            chinese: "疗法；治疗",
            acceptedChinese: ["疗法；治疗", "疗法", "治疗"],
            acceptedEnglish: ["cure"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Is there a certain cure for cancer yet?",
            translation: "癌症迄今存在有效的治疗方法吗?"
        ),
        WordItem(
            english: "garlic",
            chinese: "大蒜",
            acceptedChinese: ["大蒜"],
            acceptedEnglish: ["garlic"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "This soup has a savor of garlic.",
            translation: "这汤有大蒜味。"
        ),
        WordItem(
            english: "lemon",
            chinese: "柠檬",
            acceptedChinese: ["柠檬"],
            acceptedEnglish: ["lemon"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She drank a glass of lemon juice.",
            translation: "她喝了一杯柠檬汁。"
        ),
        WordItem(
            english: "pharmacy",
            chinese: "药店；药房",
            acceptedChinese: ["药店；药房", "药店", "药房"],
            acceptedEnglish: ["pharmacy"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He just was engaged in the pharmacy since he was 16 years old.",
            translation: "他十六岁开始就在药店工作。"
        ),
        WordItem(
            english: "remedy",
            chinese: "补救（法）；药物",
            acceptedChinese: ["补救；药物", "补救", "药物", "补救（法）；药物"],
            acceptedEnglish: ["remedy"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "If I made a mistake, I will try to have a remedy.",
            translation: "如果犯错的话我会补救的。"
        ),
        WordItem(
            english: "soothe",
            chinese: "减轻；缓和（疼痛）",
            acceptedChinese: ["减轻；缓和", "减轻", "缓和", "减轻；缓和（疼痛）"],
            acceptedEnglish: ["soothe"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "She tried to soothe her nerves.",
            translation: "她努力抚慰她的紧张感。"
        ),
        WordItem(
            english: "soothing",
            chinese: "舒缓的；镇静的",
            acceptedChinese: ["舒缓的；镇静的", "舒缓的", "镇静的"],
            acceptedEnglish: ["soothing"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It is likely to have a soothing effect on him.",
            translation: "这样很可能对他产生一种镇定的效用。"
        ),
        WordItem(
            english: "sore",
            chinese: "（发炎）疼痛的",
            acceptedChinese: ["疼痛的", "（发炎）疼痛的"],
            acceptedEnglish: ["sore"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "I’ve got a sore throat.",
            translation: "我喉咙痛。"
        ),
        WordItem(
            english: "spice",
            chinese: "香料；风味",
            acceptedChinese: ["香料；风味", "香料", "风味"],
            acceptedEnglish: ["spice"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The spice imparts an Eastern flavor to the dish.",
            translation: "这种香料会给菜肴添加一种东方风味。"
        ),
        WordItem(
            english: "steam",
            chinese: "蒸汽",
            acceptedChinese: ["蒸汽"],
            acceptedEnglish: ["steam"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Steam trains gave way to electric trains.",
            translation: "蒸汽火车被电气火车取代了。"
        ),
        WordItem(
            english: "towel",
            chinese: "毛巾",
            acceptedChinese: ["毛巾"],
            acceptedEnglish: ["towel"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She had a towel draped around he neck.",
            translation: "她把一条毛巾挂在脖子上。"
        ),
        WordItem(
            english: "treat",
            chinese: "治疗；医治",
            acceptedChinese: ["治疗；医治", "治疗", "医治"],
            acceptedEnglish: ["treat"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "We must treat everybody alike.",
            translation: "我们要一视同仁。"
        ),
        WordItem(
            english: "a teaspoonful of",
            chinese: "一茶匙的……",
            acceptedChinese: ["一茶匙的……"],
            acceptedEnglish: ["a teaspoonful of"],
            phonetic: "",
            partOfSpeech: "",
            example: "Put a teaspoonful of salt into the pan.",
            translation: "往锅里放一茶匙盐。"
        ),
        WordItem(
            english: "under the weather",
            chinese: "身体不大舒服",
            acceptedChinese: ["身体不大舒服"],
            acceptedEnglish: ["under the weather"],
            phonetic: "",
            partOfSpeech: "",
            example: "Today I’m under the weather.",
            translation: "今天我身体不大舒服。"
        ),
    ]

    private static let base2Unit7: [WordItem] = [
        WordItem(
            english: "amazing",
            chinese: "令人吃惊的",
            acceptedChinese: ["令人吃惊的"],
            acceptedEnglish: ["amazing"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "It’s amazing how often you see drivers using mobile phones.",
            translation: "常常看到司机在打手机，真让人难以置信。"
        ),
        WordItem(
            english: "application",
            chinese: "申请；请求",
            acceptedChinese: ["申请；请求", "申请", "请求"],
            acceptedEnglish: ["application"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Applications must be made out in triplicate.",
            translation: "申请书必须填写一式三份。"
        ),
        WordItem(
            english: "experience",
            chinese: "（某项工作或活动方面的）经验",
            acceptedChinese: ["经验", "（某项工作或活动方面的）经验"],
            acceptedEnglish: ["experience"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Despite his lack of experience, he got the job.",
            translation: "他虽然经验不足，但还是获得了这份工作。"
        ),
        WordItem(
            english: "interview",
            chinese: "面试；采访",
            acceptedChinese: ["面试；采访", "面试", "采访"],
            acceptedEnglish: ["interview"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The job interview is always a crucial part of the hiring process.",
            translation: "工作面试一直是招聘过程中的一个重要环节。"
        ),
        WordItem(
            english: "manager",
            chinese: "经理；管理者",
            acceptedChinese: ["经理；管理者", "经理", "管理者"],
            acceptedEnglish: ["manager"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Our new manager is very easy to get on with.",
            translation: "我们的新经理非常随和。"
        ),
        WordItem(
            english: "part-time",
            chinese: "兼职的；业余的",
            acceptedChinese: ["兼职的；业余的", "兼职的", "业余的"],
            acceptedEnglish: ["part-time"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "He is a part-time accountant.",
            translation: "他是一名兼职会计。"
        ),
        WordItem(
            english: "receptionist",
            chinese: "接待员",
            acceptedChinese: ["接待员"],
            acceptedEnglish: ["receptionist"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "She is a receptionist in a clinic.",
            translation: "她在一家诊所做接待员。"
        ),
        WordItem(
            english: "salesclerk",
            chinese: "销售员；营业员",
            acceptedChinese: ["销售员；营业员", "销售员", "营业员"],
            acceptedEnglish: ["salesclerk"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Will the salesclerk scan my purchase?",
            translation: "售货员会扫描我买下的东西吗？"
        ),
        WordItem(
            english: "supervise",
            chinese: "监督；指导",
            acceptedChinese: ["监督；指导", "监督", "指导"],
            acceptedEnglish: ["supervise"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "I supervise the packing of all mail orders.",
            translation: "我负责监督所有邮购商品的包装过程。"
        ),
        WordItem(
            english: "cash register",
            chinese: "现金出纳机",
            acceptedChinese: ["现金出纳机"],
            acceptedEnglish: ["cash register"],
            phonetic: "",
            partOfSpeech: "",
            example: "I stand in line at the cash register.",
            translation: "我在收银台前排队。"
        ),
        WordItem(
            english: "accounting",
            chinese: "会计；会计学",
            acceptedChinese: ["会计；会计学", "会计", "会计学"],
            acceptedEnglish: ["accounting"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The courses includes accounting, management, and international trade.",
            translation: "课程包括会计学、管理学以及国际贸易。"
        ),
        WordItem(
            english: "attitude",
            chinese: "态度",
            acceptedChinese: ["态度"],
            acceptedEnglish: ["attitude"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "My staff must have a can-do attitude.",
            translation: "我的员工须具备乐观进取的态度。"
        ),
        WordItem(
            english: "employee",
            chinese: "雇员",
            acceptedChinese: ["雇员"],
            acceptedEnglish: ["employee"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I’m not a permanent employee; I’m working here on a fixed-term contract.",
            translation: "我并不是永久雇员, 而是根据定期合同在此工作的。"
        ),
        WordItem(
            english: "apply for",
            chinese: "申请",
            acceptedChinese: ["申请"],
            acceptedEnglish: ["apply for"],
            phonetic: "",
            partOfSpeech: "",
            example: "They haven’t applied for the visa yet.",
            translation: "他们还没有申请签证。"
        ),
        WordItem(
            english: "Everything goes smoothly.",
            chinese: "一切顺利。",
            acceptedChinese: ["一切顺利。"],
            acceptedEnglish: ["everything goes smoothly.", "everything goes smoothly"],
            phonetic: "",
            partOfSpeech: "",
            example: "I hope everything goes smoothly.",
            translation: "我希望一切顺利。"
        ),
        WordItem(
            english: "major in",
            chinese: "主修",
            acceptedChinese: ["主修"],
            acceptedEnglish: ["major in"],
            phonetic: "",
            partOfSpeech: "",
            example: "I was majoring in computer science at university.",
            translation: "我在大学主修计算机科学。"
        ),
        WordItem(
            english: "on the weekends",
            chinese: "在周末",
            acceptedChinese: ["在周末"],
            acceptedEnglish: ["on the weekends"],
            phonetic: "",
            partOfSpeech: "",
            example: "I usually play basketball on the weekends.",
            translation: "我经常周末打篮球。"
        ),
        WordItem(
            english: "the same as",
            chinese: "与……一样",
            acceptedChinese: ["与……一样"],
            acceptedEnglish: ["the same as"],
            phonetic: "",
            partOfSpeech: "",
            example: "The price is exactly the same as a year ago.",
            translation: "这个价格和去年一模一样。"
        ),
        WordItem(
            english: "admit",
            chinese: "承认",
            acceptedChinese: ["承认"],
            acceptedEnglish: ["admit"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "Did he admit breaking the window?",
            translation: "他承认了窗子是他打破的吗？"
        ),
        WordItem(
            english: "advisor",
            chinese: "顾问",
            acceptedChinese: ["顾问"],
            acceptedEnglish: ["advisor"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He integrated his advisor’s suggestions into 	his plan.",
            translation: "他把顾问的若干建议纳入了计划。"
        ),
        WordItem(
            english: "ambitious",
            chinese: "有抱负的；有野心的",
            acceptedChinese: ["有抱负的；有野心的", "有抱负的", "有野心的"],
            acceptedEnglish: ["ambitious"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The ambitious young man used his friends to further his career.",
            translation: "这位野心勃勃的年轻人利用朋友来推动 他事业的发展。"
        ),
        WordItem(
            english: "candidate",
            chinese: "求职者；候选人",
            acceptedChinese: ["求职者；候选人", "求职者", "候选人"],
            acceptedEnglish: ["candidate"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I consider that he is the best candidate.",
            translation: "我认为他是最合适的候选人。"
        ),
        WordItem(
            english: "comment",
            chinese: "评论；发表意见",
            acceptedChinese: ["评论；发表意见", "评论", "发表意见"],
            acceptedEnglish: ["comment"],
            phonetic: "",
            partOfSpeech: "v.&n.",
            example: "It created wide comment in the press.",
            translation: "这引起报界广泛的评论。"
        ),
        WordItem(
            english: "document",
            chinese: "文件；公文",
            acceptedChinese: ["文件；公文", "文件", "公文"],
            acceptedEnglish: ["document"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He made changes, and then put the document away.",
            translation: "他做出修改，接着放好了文档。"
        ),
        WordItem(
            english: "impact",
            chinese: "影响；作用",
            acceptedChinese: ["影响；作用", "影响", "作用"],
            acceptedEnglish: ["impact"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "It’s difficult to assess the impact of the President’s speech.",
            translation: "总统讲话的影响很难估计。"
        ),
        WordItem(
            english: "negative",
            chinese: "负面的；消极的",
            acceptedChinese: ["负面的；消极的", "负面的", "消极的"],
            acceptedEnglish: ["negative"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Congress has assumed some negative functions.",
            translation: "国会发挥了一些消极作用。"
        ),
        WordItem(
            english: "offer",
            chinese: "提供",
            acceptedChinese: ["提供"],
            acceptedEnglish: ["offer"],
            phonetic: "",
            partOfSpeech: "v.&n.",
            example: "Some software offers more support to new users.",
            translation: "有一些软件为新手用户提供更多的支持和帮助。"
        ),
        WordItem(
            english: "performance",
            chinese: "表现；表演",
            acceptedChinese: ["表现；表演", "表现", "表演"],
            acceptedEnglish: ["performance"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Her performance gripped the audience.",
            translation: "她的表演深深地吸引了观众。"
        ),
        WordItem(
            english: "realistic",
            chinese: "现实的",
            acceptedChinese: ["现实的"],
            acceptedEnglish: ["realistic"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Stop daydreaming and be realistic.",
            translation: "别空想了，还是现实点吧。"
        ),
        WordItem(
            english: "responsibility",
            chinese: "责任；职责",
            acceptedChinese: ["责任；职责", "责任", "职责"],
            acceptedEnglish: ["responsibility"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The error may not be your fault, but it’s your responsibility.",
            translation: "错误可能不是你犯的，但是有你的责任。"
        ),
        WordItem(
            english: "weakness",
            chinese: "弱点",
            acceptedChinese: ["弱点"],
            acceptedEnglish: ["weakness"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He is consciously trying to overcome his weakness.",
            translation: "他有意识地在克服自己的缺点。"
        ),
        WordItem(
            english: "workplace",
            chinese: "工作场所",
            acceptedChinese: ["工作场所"],
            acceptedEnglish: ["workplace"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Computers have brought about many changes in the workplace.",
            translation: "计算机给工作场所带来了许多变化。"
        ),
    ]

    private static let base2Unit8: [WordItem] = [
        WordItem(
            english: "broadcast",
            chinese: "（广播或电视）播出；播送",
            acceptedChinese: ["播出；播送", "播出", "播送", "（广播或电视）播出；播送"],
            acceptedEnglish: ["broadcast"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Broadcast news was accurate and reliable but deadly dull.",
            translation: "新闻广播准确可靠但却非常枯燥。"
        ),
        WordItem(
            english: "business",
            chinese: "生意；商业",
            acceptedChinese: ["生意；商业", "生意", "商业"],
            acceptedEnglish: ["business"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "They worried that German companies would lose business.",
            translation: "他们担心德国公司会失去生意。"
        ),
        WordItem(
            english: "commerce",
            chinese: "商业；贸易",
            acceptedChinese: ["商业；贸易", "商业", "贸易"],
            acceptedEnglish: ["commerce"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Our overseas commerce has increased a great deal.",
            translation: "我们的海外贸易已大大增加。"
        ),
        WordItem(
            english: "data",
            chinese: "资料；信息",
            acceptedChinese: ["资料；信息", "资料", "信息"],
            acceptedEnglish: ["data"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "If you lose these data, I’ll never forgive you.",
            translation: "你要是把这些资料弄丢了， 我可不饶你。"
        ),
        WordItem(
            english: "democratic",
            chinese: "民主的",
            acceptedChinese: ["民主的"],
            acceptedEnglish: ["democratic"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The country will hold democratic elections within a year.",
            translation: "该国将在一年之内举行民主选举。"
        ),
        WordItem(
            english: "due",
            chinese: "应完成的；到期的",
            acceptedChinese: ["应完成的；到期的", "应完成的", "到期的"],
            acceptedEnglish: ["due"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Your first premium is now due.",
            translation: "你的第一期保险现已到期。"
        ),
        WordItem(
            english: "election",
            chinese: "（尤指政府的）选举",
            acceptedChinese: ["选举", "（尤指政府的）选举"],
            acceptedEnglish: ["election"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The town was in a turmoil during the election.",
            translation: "该城镇在选举期间陷入了混乱。"
        ),
        WordItem(
            english: "experiment",
            chinese: "实验",
            acceptedChinese: ["实验"],
            acceptedEnglish: ["experiment"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "They gained greatly from this experiment.",
            translation: "在这次试验中，他们收获很大。"
        ),
        WordItem(
            english: "goal",
            chinese: "目标；目的",
            acceptedChinese: ["目标；目的", "目标", "目的"],
            acceptedEnglish: ["goal"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Managing disks and files is not a user goal.",
            translation: "管理磁盘和文件并不是用户的目标。"
        ),
        WordItem(
            english: "journalism",
            chinese: "新闻业；新闻工作",
            acceptedChinese: ["新闻业；新闻工作", "新闻业", "新闻工作"],
            acceptedEnglish: ["journalism"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "A great interest for letters threw the young man into journalism.",
            translation: "对文学的强烈爱好使这位青年进入了新闻界。"
        ),
        WordItem(
            english: "media",
            chinese: "媒体；传媒",
            acceptedChinese: ["媒体；传媒", "媒体", "传媒"],
            acceptedEnglish: ["media"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Media sector is not mere business.",
            translation: "传媒业不仅是一盘生意。"
        ),
        WordItem(
            english: "politics",
            chinese: "（国家或特定地区的）政治",
            acceptedChinese: ["政治", "（国家或特定地区的）政治"],
            acceptedEnglish: ["politics"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "Besides English, we study politics and Chinese.",
            translation: "除了英语，我们还学习政治和语文。"
        ),
        WordItem(
            english: "president",
            chinese: "总统；主席",
            acceptedChinese: ["总统；主席", "总统", "主席"],
            acceptedEnglish: ["president"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The President misspoke on that.",
            translation: "在那一点上总统讲错了。"
        ),
        WordItem(
            english: "report",
            chinese: "报告；汇报",
            acceptedChinese: ["报告；汇报", "报告", "汇报"],
            acceptedEnglish: ["report"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "His report and yours disagreed.",
            translation: "他的报告与你的报告不一致。"
        ),
        WordItem(
            english: "semester",
            chinese: "学期",
            acceptedChinese: ["学期"],
            acceptedEnglish: ["semester"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "I plan to take biochemistry this semester.",
            translation: "这学期我准备选修生物化学。"
        ),
        WordItem(
            english: "surgeon",
            chinese: "外科医生",
            acceptedChinese: ["外科医生"],
            acceptedEnglish: ["surgeon"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The surgeon explored the wound.",
            translation: "那位外科医生仔细查看了伤口。"
        ),
        WordItem(
            english: "be interested in",
            chinese: "对……感兴趣",
            acceptedChinese: ["对……感兴趣"],
            acceptedEnglish: ["be interested in"],
            phonetic: "",
            partOfSpeech: "",
            example: "I think you may be interested in our new 	product.",
            translation: "我想你可能会对我们的新产品感兴趣 。"
        ),
        WordItem(
            english: "decide to do",
            chinese: "决定做",
            acceptedChinese: ["决定做"],
            acceptedEnglish: ["decide to do"],
            phonetic: "",
            partOfSpeech: "",
            example: "When they decide to do something, they 	will not quit until they finish it.",
            translation: "一旦他们决定做某件事，他们就会坚持下去直	到完成。"
        ),
        WordItem(
            english: "social studies",
            chinese: "社会科学课程",
            acceptedChinese: ["社会科学课程"],
            acceptedEnglish: ["social studies"],
            phonetic: "",
            partOfSpeech: "",
            example: "Social studies is the study of how man 	lives in societies.",
            translation: "社科课程是研究人们怎样在社会中生活的。"
        ),
        WordItem(
            english: "stay up",
            chinese: "熬夜",
            acceptedChinese: ["熬夜"],
            acceptedEnglish: ["stay up"],
            phonetic: "",
            partOfSpeech: "",
            example: "I am going to stay up late to finish my paper.",
            translation: "为了完成报告我打算熬夜。"
        ),
        WordItem(
            english: "actor",
            chinese: "演员（尤指男演员）",
            acceptedChinese: ["演员", "演员（尤指男演员）"],
            acceptedEnglish: ["actor"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He finally realized his dream of becoming an actor.",
            translation: "他当演员的梦想终于实现了。"
        ),
        WordItem(
            english: "event",
            chinese: "事件；大事",
            acceptedChinese: ["事件；大事", "事件", "大事"],
            acceptedEnglish: ["event"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He exaggerated the importance of the event.",
            translation: "他夸大了这次事件的重要性。"
        ),
        WordItem(
            english: "investigative",
            chinese: "调查性的",
            acceptedChinese: ["调查性的"],
            acceptedEnglish: ["investigative"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "This is our investigative report.",
            translation: "这就是我们的调查性报告。"
        ),
        WordItem(
            english: "pattern",
            chinese: "范例；榜样",
            acceptedChinese: ["范例；榜样", "范例", "榜样"],
            acceptedEnglish: ["pattern"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The book set the pattern for over 40 similar historical romances.",
            translation: "这本书为40多本类似的历史爱情小说树立了典范。"
        ),
        WordItem(
            english: "program",
            chinese: "节目；程序",
            acceptedChinese: ["节目；程序", "节目", "程序"],
            acceptedEnglish: ["program"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "For actors, it is important to know exactly what is happening in a program.",
            translation: "对于演员来说，了解节目中到底发生了什么 很重要。"
        ),
        WordItem(
            english: "soccer",
            chinese: "足球",
            acceptedChinese: ["足球"],
            acceptedEnglish: ["soccer"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The soccer team had won no games, but it hadn’t lost heart.",
            translation: "这支足球队虽然没赢过一场球, 但队员们并没有气馁。"
        ),
        WordItem(
            english: "speech",
            chinese: "演说；演讲",
            acceptedChinese: ["演说；演讲", "演说", "演讲"],
            acceptedEnglish: ["speech"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He suited his speech to his audience.",
            translation: "他的演讲方式适合他的听众。"
        ),
        WordItem(
            english: "suggestion",
            chinese: "建议；意见",
            acceptedChinese: ["建议；意见", "建议", "意见"],
            acceptedEnglish: ["suggestion"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He has given me a helpful suggestion.",
            translation: "他给我提了一项有益的建议。"
        ),
        WordItem(
            english: "upcoming",
            chinese: "即将来到的；即将出现的",
            acceptedChinese: ["即将来到的；即将出现的", "即将来到的", "即将出现的"],
            acceptedEnglish: ["upcoming"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "May the people of the nation live happily and wealthily this upcoming year.",
            translation: "愿新的一年里国富民安。"
        ),
        WordItem(
            english: "fill up",
            chinese: "填表",
            acceptedChinese: ["填表"],
            acceptedEnglish: ["fill up"],
            phonetic: "",
            partOfSpeech: "",
            example: "Fill up the form according to the instruction.",
            translation: "请按照说明将表填好。"
        ),
        WordItem(
            english: "make sense",
            chinese: "讲得通；理解",
            acceptedChinese: ["讲得通；理解", "讲得通", "理解"],
            acceptedEnglish: ["make sense"],
            phonetic: "",
            partOfSpeech: "",
            example: "This sentence just doesn’t make sense, no matter how you read it.",
            translation: "无论你怎样读这个句子，它都讲不通。"
        ),
        WordItem(
            english: "sign up",
            chinese: "报名",
            acceptedChinese: ["报名"],
            acceptedEnglish: ["sign up"],
            phonetic: "",
            partOfSpeech: "",
            example: "That sounds fantastic. Where do I go to sign up for that tour?",
            translation: "听起来很不错。我到哪里去报名参加呢？"
        ),
        WordItem(
            english: "enhance",
            chinese: "增强；提高",
            acceptedChinese: ["增强；提高", "增强", "提高"],
            acceptedEnglish: ["enhance"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "We will strive to develop education and enhance the overall quality of our nationals.",
            translation: "振兴教育事业，全面提高国民素质。"
        ),
        WordItem(
            english: "fair",
            chinese: "公平的；合理的",
            acceptedChinese: ["公平的；合理的", "公平的", "合理的"],
            acceptedEnglish: ["fair"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "Did you receive fair treatment?",
            translation: "你受到公正的待遇了吗？"
        ),
        WordItem(
            english: "link",
            chinese: "连接",
            acceptedChinese: ["连接"],
            acceptedEnglish: ["link"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "It was designed to link computers at first.",
            translation: "最初它是被用来连接电脑的。"
        ),
        WordItem(
            english: "observe",
            chinese: "观察；研究",
            acceptedChinese: ["观察；研究", "观察", "研究"],
            acceptedEnglish: ["observe"],
            phonetic: "",
            partOfSpeech: "v.",
            example: "He liked to observe the behaviour of insects when he was a child.",
            translation: "他小时候就喜欢观察昆虫的习性。"
        ),
        WordItem(
            english: "opportunity",
            chinese: "机会；机遇",
            acceptedChinese: ["机会；机遇", "机会", "机遇"],
            acceptedEnglish: ["opportunity"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "He capitalizes on every opportunity that comes his way.",
            translation: "他利用一切有利于自己的机会。"
        ),
        WordItem(
            english: "passerby",
            chinese: "过路人；经过者",
            acceptedChinese: ["过路人；经过者", "过路人", "经过者"],
            acceptedEnglish: ["passerby"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "A passerby told me the time.",
            translation: "一个过路人告诉了我时间。"
        ),
        WordItem(
            english: "peanut",
            chinese: "花生",
            acceptedChinese: ["花生"],
            acceptedEnglish: ["peanut"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The peanut develops below the ground.",
            translation: "花生在地下结果。"
        ),
        WordItem(
            english: "political",
            chinese: "政治的",
            acceptedChinese: ["政治的"],
            acceptedEnglish: ["political"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "The government is facing another political crisis.",
            translation: "该政府正面临着另一场政治危机。"
        ),
        WordItem(
            english: "psychological",
            chinese: "心理的；精神的",
            acceptedChinese: ["心理的；精神的", "心理的", "精神的"],
            acceptedEnglish: ["psychological"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "She was able to maintain a psychological advantage.",
            translation: "她能够保持一种心理上的优势。"
        ),
        WordItem(
            english: "slogan",
            chinese: "标语；口号",
            acceptedChinese: ["标语；口号", "标语", "口号"],
            acceptedEnglish: ["slogan"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "“Safety first” is our slogan.",
            translation: "“安全第一”是我们的口号。"
        ),
        WordItem(
            english: "squirrel",
            chinese: "松鼠",
            acceptedChinese: ["松鼠"],
            acceptedEnglish: ["squirrel"],
            phonetic: "",
            partOfSpeech: "n.",
            example: "The squirrel makes a store of nuts for the winter.",
            translation: "松鼠贮藏坚果以备过冬。"
        ),
        WordItem(
            english: "weird",
            chinese: "奇异的；怪诞的",
            acceptedChinese: ["奇异的；怪诞的", "奇异的", "怪诞的"],
            acceptedEnglish: ["weird"],
            phonetic: "",
            partOfSpeech: "adj.",
            example: "She has some weird ideas.",
            translation: "她有一些奇怪的念头。"
        ),
        WordItem(
            english: "cater for",
            chinese: "满足；迎合",
            acceptedChinese: ["满足；迎合", "满足", "迎合"],
            acceptedEnglish: ["cater for"],
            phonetic: "",
            partOfSpeech: "",
            example: "TV programs must cater for many different tastes.",
            translation: "电视节目必须迎合各种人的爱好。"
        ),
        WordItem(
            english: "no wonder",
            chinese: "难怪",
            acceptedChinese: ["难怪"],
            acceptedEnglish: ["no wonder"],
            phonetic: "",
            partOfSpeech: "",
            example: "No wonder she felt so raw and alone.",
            translation: "难怪她感到那么阴郁和孤独。"
        ),
        WordItem(
            english: "University of Kentucky",
            chinese: "肯塔基大学",
            acceptedChinese: ["肯塔基大学"],
            acceptedEnglish: ["university of kentucky"],
            phonetic: "",
            partOfSpeech: "",
            example: "This is a young man who absolutely loves University of Kentucky basketball.",
            translation: "这是一个非常喜爱肯塔基大学篮球队的年轻人。"
        ),
    ]

    static let allUnits: [WordUnit] { books.flatMap(\.units) }

    static func book(id: String) -> WordBook? { books.first { $0.id == id } }

    static func unit(bookId: String, unitId: String) -> WordUnit? {
        book(id: bookId)?.units.first { $0.id == unitId }
    }
}
