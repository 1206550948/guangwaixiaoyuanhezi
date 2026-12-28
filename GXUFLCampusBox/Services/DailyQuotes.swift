import Foundation

/// 每日晨间通知里附带的鼓励语（有课没课都加）。
/// 在线优先：由 `QuoteService` 从「一言」API 抓取并按日期缓存（见 `AppModel.quoteCache`）；
/// 这里的 120 条内置文案整理自常见古诗文名句与公开励志格言，作为离线 / 抓取失败时的兜底，
/// 按日期序号轮换，一个轮换周期内不会重复。
struct DailyQuote: Codable, Hashable {
    let text: String
    let author: String
}

enum DailyQuotes {
    static let all: [DailyQuote] = [
        DailyQuote(text: "千里之行，始于足下。", author: "老子"),
        DailyQuote(text: "不积跬步，无以至千里。", author: "荀子"),
        DailyQuote(text: "路虽远，行则将至；事虽难，做则必成。", author: "《荀子》"),
        DailyQuote(text: "天行健，君子以自强不息。", author: "《周易》"),
        DailyQuote(text: "地势坤，君子以厚德载物。", author: "《周易》"),
        DailyQuote(text: "穷则变，变则通，通则久。", author: "《周易》"),
        DailyQuote(text: "志不求易者成，事不避难者进。", author: "《后汉书》"),
        DailyQuote(text: "长风破浪会有时，直挂云帆济沧海。", author: "李白"),
        DailyQuote(text: "会当凌绝顶，一览众山小。", author: "杜甫"),
        DailyQuote(text: "天生我材必有用，千金散尽还复来。", author: "李白"),
        DailyQuote(text: "大鹏一日同风起，扶摇直上九万里。", author: "李白"),
        DailyQuote(text: "仰天大笑出门去，我辈岂是蓬蒿人。", author: "李白"),
        DailyQuote(text: "俱怀逸兴壮思飞，欲上青天揽明月。", author: "李白"),
        DailyQuote(text: "莫愁前路无知己，天下谁人不识君。", author: "高适"),
        DailyQuote(text: "山重水复疑无路，柳暗花明又一村。", author: "陆游"),
        DailyQuote(text: "纸上得来终觉浅，绝知此事要躬行。", author: "陆游"),
        DailyQuote(text: "问渠那得清如许？为有源头活水来。", author: "朱熹"),
        DailyQuote(text: "少年易老学难成，一寸光阴不可轻。", author: "朱熹"),
        DailyQuote(text: "等闲识得东风面，万紫千红总是春。", author: "朱熹"),
        DailyQuote(text: "读书之法，在循序而渐进，熟读而精思。", author: "朱熹"),
        DailyQuote(text: "为学正如撑上水船，一篙不可放缓。", author: "朱熹"),
        DailyQuote(text: "宝剑锋从磨砺出，梅花香自苦寒来。", author: "《警世贤文》"),
        DailyQuote(text: "学如逆水行舟，不进则退。", author: "《增广贤文》"),
        DailyQuote(text: "一寸光阴一寸金，寸金难买寸光阴。", author: "《增广贤文》"),
        DailyQuote(text: "一年之计在于春，一日之计在于晨。", author: "《增广贤文》"),
        DailyQuote(text: "业精于勤，荒于嬉；行成于思，毁于随。", author: "韩愈"),
        DailyQuote(text: "书山有路勤为径，学海无涯苦作舟。", author: "韩愈"),
        DailyQuote(text: "三更灯火五更鸡，正是男儿读书时。", author: "颜真卿"),
        DailyQuote(text: "读书破万卷，下笔如有神。", author: "杜甫"),
        DailyQuote(text: "读万卷书，行万里路。", author: "董其昌"),
        DailyQuote(text: "学而不思则罔，思而不学则殆。", author: "孔子"),
        DailyQuote(text: "知之者不如好之者，好之者不如乐之者。", author: "孔子"),
        DailyQuote(text: "敏而好学，不耻下问。", author: "孔子"),
        DailyQuote(text: "三人行，必有我师焉。", author: "孔子"),
        DailyQuote(text: "学而时习之，不亦说乎。", author: "孔子"),
        DailyQuote(text: "温故而知新，可以为师矣。", author: "孔子"),
        DailyQuote(text: "工欲善其事，必先利其器。", author: "孔子"),
        DailyQuote(text: "士不可以不弘毅，任重而道远。", author: "曾子"),
        DailyQuote(text: "博学之，审问之，慎思之，明辨之，笃行之。", author: "《礼记》"),
        DailyQuote(text: "苟日新，日日新，又日新。", author: "《礼记》"),
        DailyQuote(text: "行百里者半九十。", author: "《战国策》"),
        DailyQuote(text: "锲而不舍，金石可镂。", author: "荀子"),
        DailyQuote(text: "青，取之于蓝，而青于蓝。", author: "荀子"),
        DailyQuote(text: "不登高山，不知天之高也。", author: "荀子"),
        DailyQuote(text: "不飞则已，一飞冲天；不鸣则已，一鸣惊人。", author: "《史记》"),
        DailyQuote(text: "燕雀安知鸿鹄之志哉。", author: "《史记》"),
        DailyQuote(text: "有志者，事竟成。", author: "《后汉书》"),
        DailyQuote(text: "精诚所至，金石为开。", author: "《后汉书》"),
        DailyQuote(text: "失之东隅，收之桑榆。", author: "《后汉书》"),
        DailyQuote(text: "海纳百川，有容乃大。", author: "林则徐"),
        DailyQuote(text: "壁立千仞，无欲则刚。", author: "林则徐"),
        DailyQuote(text: "不畏浮云遮望眼，自缘身在最高层。", author: "王安石"),
        DailyQuote(text: "千磨万击还坚劲，任尔东西南北风。", author: "郑燮"),
        DailyQuote(text: "咬定青山不放松，立根原在破岩中。", author: "郑燮"),
        DailyQuote(text: "沉舟侧畔千帆过，病树前头万木春。", author: "刘禹锡"),
        DailyQuote(text: "千淘万漉虽辛苦，吹尽狂沙始到金。", author: "刘禹锡"),
        DailyQuote(text: "谁道人生无再少？门前流水尚能西。", author: "苏轼"),
        DailyQuote(text: "竹杖芒鞋轻胜马，谁怕？一蓑烟雨任平生。", author: "苏轼"),
        DailyQuote(text: "回首向来萧瑟处，归去，也无风雨也无晴。", author: "苏轼"),
        DailyQuote(text: "莫听穿林打叶声，何妨吟啸且徐行。", author: "苏轼"),
        DailyQuote(text: "博观而约取，厚积而薄发。", author: "苏轼"),
        DailyQuote(text: "腹有诗书气自华。", author: "苏轼"),
        DailyQuote(text: "旧书不厌百回读，熟读深思子自知。", author: "苏轼"),
        DailyQuote(text: "欲穷千里目，更上一层楼。", author: "王之涣"),
        DailyQuote(text: "潮平两岸阔，风正一帆悬。", author: "王湾"),
        DailyQuote(text: "海日生残夜，江春入旧年。", author: "王湾"),
        DailyQuote(text: "野火烧不尽，春风吹又生。", author: "白居易"),
        DailyQuote(text: "千里始足下，高山起微尘。", author: "白居易"),
        DailyQuote(text: "试玉要烧三日满，辨材须待七年期。", author: "白居易"),
        DailyQuote(text: "人间四月芳菲尽，山寺桃花始盛开。", author: "白居易"),
        DailyQuote(text: "落红不是无情物，化作春泥更护花。", author: "龚自珍"),
        DailyQuote(text: "我劝天公重抖擞，不拘一格降人才。", author: "龚自珍"),
        DailyQuote(text: "路漫漫其修远兮，吾将上下而求索。", author: "屈原"),
        DailyQuote(text: "亦余心之所善兮，虽九死其犹未悔。", author: "屈原"),
        DailyQuote(text: "立身以立学为先，立学以读书为本。", author: "欧阳修"),
        DailyQuote(text: "疾风知劲草，板荡识诚臣。", author: "李世民"),
        DailyQuote(text: "以铜为镜，可以正衣冠；以古为镜，可以知兴替。", author: "李世民"),
        DailyQuote(text: "知不足者好学，耻下问者自满。", author: "林逋"),
        DailyQuote(text: "聪明出于勤奋，天才在于积累。", author: "华罗庚"),
        DailyQuote(text: "勤能补拙是良训，一分辛苦一分才。", author: "华罗庚"),
        DailyQuote(text: "板凳要坐十年冷，文章不写一句空。", author: "范文澜"),
        DailyQuote(text: "为中华之崛起而读书。", author: "周恩来"),
        DailyQuote(text: "与有肝胆人共事，从无字句处读书。", author: "周恩来"),
        DailyQuote(text: "其实地上本没有路，走的人多了，也便成了路。", author: "鲁迅"),
        DailyQuote(text: "哪里有天才，我是把别人喝咖啡的工夫都用在工作上了。", author: "鲁迅"),
        DailyQuote(text: "愿中国青年都摆脱冷气，只是向上走。", author: "鲁迅"),
        DailyQuote(text: "青春须早为，岂能长少年。", author: "孟郊"),
        DailyQuote(text: "春风得意马蹄疾，一日看尽长安花。", author: "孟郊"),
        DailyQuote(text: "海内存知己，天涯若比邻。", author: "王勃"),
        DailyQuote(text: "穷且益坚，不坠青云之志。", author: "王勃"),
        DailyQuote(text: "老当益壮，宁移白首之心。", author: "王勃"),
        DailyQuote(text: "东隅已逝，桑榆非晚。", author: "王勃"),
        DailyQuote(text: "山高自有客行路，水深自有渡船人。", author: "《西游记》"),
        DailyQuote(text: "只要功夫深，铁杵磨成针。", author: "民间谚语"),
        DailyQuote(text: "世上无难事，只怕有心人。", author: "民间谚语"),
        DailyQuote(text: "种一棵树最好的时间是十年前，其次是现在。", author: "谚语"),
        DailyQuote(text: "星光不问赶路人，时光不负有心人。", author: "现代格言"),
        DailyQuote(text: "越努力，越幸运。", author: "现代格言"),
        DailyQuote(text: "你只管努力，剩下的交给时间。", author: "现代格言"),
        DailyQuote(text: "慢慢来，比较快。", author: "现代格言"),
        DailyQuote(text: "所有的惊艳，都来自长久的努力。", author: "现代格言"),
        DailyQuote(text: "把每一个平凡的日子，过成自己喜欢的样子。", author: "现代格言"),
        DailyQuote(text: "前路浩浩荡荡，万事尽可期待。", author: "现代格言"),
        DailyQuote(text: "追光的人，终会光芒万丈。", author: "现代格言"),
        DailyQuote(text: "保持热爱，奔赴山海。", author: "现代格言"),
        DailyQuote(text: "心怀热爱，静待花开。", author: "现代格言"),
        DailyQuote(text: "与其焦虑，不如行动。", author: "现代格言"),
        DailyQuote(text: "慢慢变好，是给自己最好的礼物。", author: "现代格言"),
        DailyQuote(text: "认真生活，就能找到生活藏起来的糖果。", author: "现代格言"),
        DailyQuote(text: "别急，你想要的，岁月都会给你。", author: "现代格言"),
        DailyQuote(text: "每一次早起，都是在和更好的自己见面。", author: "现代格言"),
        DailyQuote(text: "保持好奇，保持热爱。", author: "现代格言"),
        DailyQuote(text: "你若盛开，清风自来。", author: "三毛"),
        DailyQuote(text: "岁月不居，时节如流。", author: "孔融"),
        DailyQuote(text: "未来可期，人间值得。", author: "现代格言"),
        DailyQuote(text: "好好吃饭，好好睡觉，好好努力。", author: "现代格言"),
        DailyQuote(text: "不必仰望别人，自己亦是风景。", author: "现代格言"),
        DailyQuote(text: "每天进步一点点，就是最好的状态。", author: "现代格言"),
        DailyQuote(text: "少年辛苦终身事，莫向光阴惰寸功。", author: "杜荀鹤")
    ]

    /// 以 2026-01-01 为起点按天轮换；周期等于文案总数，周期内不重复。
    static func quote(for date: Date) -> DailyQuote {
        guard !all.isEmpty else {
            return DailyQuote(text: "今天也要加油。", author: "广外校园盒子")
        }
        let calendar = DateSupport.calendar
        let day = calendar.startOfDay(for: date)
        let epoch = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1)) ?? day
        let days = calendar.dateComponents([.day], from: epoch, to: day).day ?? 0
        let index = ((days % all.count) + all.count) % all.count
        return all[index]
    }
}
