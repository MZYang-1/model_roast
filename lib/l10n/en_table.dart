// 英文文案表：key 为界面里的中文字面量原文，value 为对应英文。
// 占位符统一写作 {name} 形式，由 L10n.f 替换。
// 由 tools/localize_ui.py 提取的词条清单生成，缺词条时界面回落中文。
const Map<String, String> enTable = <String, String>{
  // ---- 品牌与标题 ----
  'AI吐槽大会': 'Roastboard',
  'AI吐槽大会 · AI格测试': 'Roastboard',
  'AI吐槽大会 · Roastboard': 'Roastboard',
  'sharedPrefsProvider 未初始化': 'sharedPrefsProvider not initialised',

  // ---- 底部导航与页面标题 ----
  '锐评': 'Test',
  '我的': 'Mine',
  '吐槽墙': 'Roast wall',
  '段位榜': 'Tier board',
  '今日吐槽': "Today's roast",
  '测试记录': 'Test history',
  '我的自定义模型': 'My custom models',
  '我的大模型段位榜': 'My AI tier board',
  '关于': 'About',
  '免责声明': 'Disclaimer',
  '再看一遍免责声明': 'Read the disclaimer again',

  // ---- 首页 ----
  '给它做个 AI 格测试': 'Run an AI personality test',
  '选一个模型，回答 11 道题，看它到底是什么人格、排在哪个段位。':
      'Pick a model, answer 11 questions, and see what personality it really has and where it ranks.',
  '已收录 {count} 个模型': '{count} models on file',
  '分类': 'Category',
  '文本': 'Text',
  '图像': 'Image',
  '视频': 'Video',
  '音频': 'Audio',
  '其他': 'Other',
  '地区': 'Region',
  '全部': 'All',
  '国内': 'Domestic',
  '海外': 'Overseas',
  '这个分类还没有模型，点右下角加一个':
      'No models in this category yet — add one (bottom right)',
  '素材加载失败：{e}': 'Could not load assets: {e}',
  '未知厂商': 'Unknown vendor',
  '自定义': 'Custom',

  // ---- 答题页 ----
  '上一题': 'Back',
  '下一题': 'Next',
  '开始测试': 'Start the test',
  '提交': 'Submit',
  '它最让你无语的一点': 'The thing that leaves you speechless',
  '它又干什么离谱的事了？': 'What did it do this time?',
  '经典实验 · {title}': 'Classic experiment · {title}',
  '实验观察': 'Lab notes',

  // ---- 结果页 ----
  '诊断结果': 'The verdict',
  '的 AI 格诊断': 'AI personality read',
  '六维画像': 'Six-axis profile',
  '人格解读': 'Personality read',
  '段位：{tier}': 'Tier: {tier}',
  '相似度 {sim}%': 'Match {sim}%',
  '灰色为该模型的「官方人设」，彩色为你的实测印象':
      'Grey is the vendor’s official persona; colour is your hands-on impression',
  '{model} 的拟人形态': 'The human form of {model}',
  '代表元素：{elements}': 'Elements: {elements}',
  '立绘由 AI 生成': 'Art AI-generated',
  '立绘制作中': 'Art in progress',
  '生成分享卡片': 'Create share card',
  '分享卡片': 'Share card',

  // ---- 段位榜 ----
  '夯 > 顶级 > 人上人 > NPC > 拉完了': 'GOAT > S-tier > Diva > NPC > Cooked',
  '点模型把它送进某一档，再点一次移出。':
      'Tap a model to drop it into a tier, tap again to remove it.',
  '{model} 放哪一档？': 'Where does {model} belong?',
  '未上榜的模型': 'Not on the board yet',
  '（还没人上榜）': '(nobody on the board yet)',
  '清空榜单': 'Clear board',
  '分享榜单': 'Share board',

  // ---- 六维与段位名称 ----
  '智商': 'IQ',
  '情商': 'EQ',
  '嘴硬': 'Bravado',
  '幻觉': 'Hallucination',
  '性价比': 'Value',
  '服从性': 'Obedience',
  '涨价': 'Price hikes',
  '失忆': 'Amnesia',
  '彩虹屁': 'Spin',
  '夯': 'GOAT',
  '顶级': 'S-tier',
  '人上人': 'Diva',
  'NPC': 'NPC',
  '拉完了': 'Cooked',

  // ---- 吐槽墙 ----
  '写吐槽': 'Write a roast',
  '再来一条': 'Give me another',
  '随机来一条': 'Random one',
  '随机推荐': 'Surprise me',
  '吐槽内容': 'Roast text',
  '一句话槽点': 'One-line gripe',
  '吐槽对象': 'Roast target',
  '发布到我的吐槽墙': 'Post to my wall',
  '匿名锐评人': 'Anonymous roaster',
  '锐评人昵称': 'Roaster nickname',
  '还没有吐槽，点右下角写第一条': 'No roasts yet. Write the first one (bottom right)',
  '刚刚': 'just now',
  '{n} 分钟前': '{n} min ago',
  '{n} 小时前': '{n} h ago',
  '{n} 天前': '{n} d ago',
  '「{content}」—— 吐槽 {model}': '“{content}” — roasted on {model}',
  '分享到社交媒体': 'Share to social media',
  '分享': 'Share',
  '复制': 'Copy',
  '（空）': '(empty)',

  // ---- 自定义模型编辑 ----
  '添加自定义模型': 'Add a custom model',
  '自定义添加模型': 'Add your own model',
  '自定义模型': 'Custom model',
  '模型名称': 'Model name',
  '比如：XX-Pro': 'e.g. XX-Pro',
  '厂商': 'Vendor',
  '比如：某某科技': 'e.g. Some AI Lab',
  '头像底色': 'Avatar colour',
  '一个表情当头像': 'Emoji for an avatar',
  '还没有自定义模型。': 'No custom models yet.',
  '改名': 'Rename',

  // ---- 我的 / 设置 ----
  '测试 {tests} 次 · 吐槽 {posts} 条': '{tests} tests · {posts} roasts',
  '内置 {models} 个模型、{personas} 种人格、{characters} 个拟人角色。':
      '{models} models, {personas} personalities and {characters} characters built in.',
  '还没测过，回首页挑一个模型。': 'Nothing tested yet. Pick a model on the Test tab.',
  '所有数据只存在你的手机里，不联网、不上传。':
      'All data lives on your phone. No network, no uploads.',
  '角色立绘由 AI 生成': 'Character art is AI-generated',
  '语言': 'Language',
  '界面语言': 'App language',
  '跟随系统': 'Follow system',

  // ---- 免责声明（整段合并，避免相邻字面量拼接）----
  '开始前先读一下': 'Read this before you start',
  '重要': 'Important',
  '我看懂了': 'Got it',
  '收下': 'Accept',
  '拒绝': 'Decline',
  '这是一个娱乐性质的吐槽工具。': 'This is a roast app, made for fun.',
  '所有段位、人格诊断和吐槽文案，都是作者的个人玩票观点，仅供娱乐，不构成对任何产品的事实性评价或评测结论。':
      'Every tier, personality read and roast line is the author’s personal, tongue-in-cheek opinion, for entertainment only. It is not a factual assessment or a benchmark result for any product.',
  '文中的角色立绘由 AI 生成。': 'The character art in this app is AI-generated.',
  '所有数据只保存在你自己的手机上：不联网、不上传、不收集任何个人信息。':
      'Everything stays on your own phone: no network, no uploads, no personal data collected.',
  'ChatGPT、OpenAI、Claude、Anthropic、Gemini、Google、Grok、DeepSeek、豆包、通义千问、Kimi、腾讯元宝、文心一言、智谱、MiniMax、小米 MiMo 等名称与标识均归各自权利人所有，本项目仅作评论与戏仿用途引用，与上述厂商无任何关联或背书关系。':
      'ChatGPT, OpenAI, Claude, Anthropic, Gemini, Google, Grok, DeepSeek, Doubao, Qwen, Kimi, Tencent Yuanbao, ERNIE Bot, Zhipu, MiniMax, Xiaomi MiMo and all other names and marks belong to their respective owners. They are referenced here for commentary and parody only; this project is not affiliated with, and not endorsed by, any of these vendors.',
  '商标说明': 'Trademarks',
  '保存': 'Save',
  '新来的，还不知道什么脾气': 'Just arrived — personality still loading',
  '锐评人：{name}': 'Roaster: {name}',
  '英文版金句正在路上，以下保留中文原味：':
      'English roast lines are on the way — enjoying the original Chinese for now:',
};
