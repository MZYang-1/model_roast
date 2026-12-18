# App Store 元数据 · 英文版（English Metadata）

粘贴位置：App Store Connect → 你的 App → **App Information / 版本页面 → 语言选 English**

字段长度上限：名称 30 · 副标题 30 · 关键词 100 · 推广文本 170 · 描述 4000

---

## 1. 名称与副标题

| 字段 | 建议值 | 字符数 |
|---|---|---|
| Name | `Roastboard` | 10 |
| Subtitle | `AI personality test & ranks` | 27 |

副标题备选：
- `Roast every AI model`
- `Which AI is your type?`
- `Test your AI's personality`

---

## 2. 推广文本（Promotional Text，≤170，可随时改不需送审）

```
47 AI models, 11 questions, one honest personality report. Rank them, roast them, and share your tier board as a comic card. Fully offline, no tracking.
```

---

## 3. 关键词（Keywords，≤100，逗号分隔、不要空格）

**A. 保守版（推荐，不含第三方品牌词）**

```
personality test,tierlist,chatbot,llm,benchmark,ranking,quiz,humor,meme,funny,radar,leaderboard
```

**B. 进攻版（含品牌词，检索流量更大，但有 Guideline 2.3.7 风险）**

```
chatgpt,claude,gemini,deepseek,tierlist,chatbot,llm,benchmark,personality,quiz,humor,meme
```

> 说明：苹果 2.3.7 不允许在元数据里使用第三方商标。B 版把 `chatgpt / claude / gemini / deepseek` 写进关键词，理论上可被判定违规；A 版安全，且 `tierlist / llm / benchmark` 本身就是高意图词。建议先提交 A 版，若自然量不理想再单独测 B 版。

---

## 4. 描述（Description）

```
Roastboard is a personality test for AI.

Not a benchmark, not a leaderboard of numbers — a joke that happens to be very accurate. Pick any of 47 large AI models, answer 11 questions, and find out what kind of "person" it really is.

WHAT YOU GET

• 11 questions, about 1 minute
8 everyday scenarios ("what does it do first when you show it your draft?") plus 3 classic psychology experiments: the House-Tree-Person test, "do you have consciousness?", and the trolley problem.

• A six-axis profile
Intelligence, emotional intelligence, stubbornness, hallucination rate, value for money, obedience. Your hands-on impression is drawn on top of each model's official persona, so you can see exactly where it pretends.

• 10 personality types
The Narcissistic Engineer. The People-Pleaser. The Keyboard Warrior. The Germaphobe Scholar. The man who lies with total confidence. Matched to your answers, not decided for you.

• Five tiers, no mercy
Solid / Top Tier / Talented But Difficult / NPC / Done For. Rank the models yourself and share your board.

• A roast wall
Write down the exact moment a model made you question your life choices. Browse them later. They age well.

• Shareable comic-style cards
Results, notes and tier boards export as high-resolution images ready for social media.

• Original character art
Popular models appear as anime-style characters with their own names, titles and catchphrases. All illustrations are AI-generated and labelled as such.

PRIVACY, THE WHOLE STORY

No servers. No network requests — the app works in airplane mode. No account, no sign-in, no permissions requested. Nothing you write ever leaves your device: it lives in the app's local storage and disappears when you delete it. No ads, no analytics, no tracking SDK, no subscriptions, no in-app purchases.

HEADS UP

Everything in Roastboard is entertainment. The ranks, profiles and jokes are subjective, humorous commentary from a user's point of view — they are not test results, measurements, or statements of fact, and this app is not affiliated with or endorsed by any vendor it mentions. All names and trademarks belong to their respective owners. If you disagree with a verdict, that's the point: make your own board.

Requires iOS 13.0 or later. iPhone only.
```

---

## 5. 其他建议

| 字段 | 值 |
|---|---|
| 主要类目 | Entertainment |
| 次要类目 | Utilities |
| 年龄分级 | 4+ |
| 版权 | `Roastboard` |
| 隐私政策 URL | `https://MZYang-1.github.io/model_roast/privacy.html` |
| 支持 URL | `https://MZYang-1.github.io/model_roast/support.html` |
| 营销 URL | `https://MZYang-1.github.io/model_roast/` |
| 加密合规 | 不使用非豁免加密（Info.plist 已声明） |

**What's New（首次发布可留空，后续版本可用）**

```
More models, more personas, more things to be right about.
```

---

## 8. ASO 修订 v2（2026-12-18，上线后据实测数据修正）

### 实测证据（苹果公开接口 `itunes.apple.com/search`，美区，limit=100）

| 检索词 | Roastboard 位置 |
|---|---|
| `roastboard` | **#1** |
| `roast every` | 前 100 未出现（第三方称 #185） |
| `roast ai` | 前 100 未出现 |
| `ai personality test` | 前 100 未出现 |
| `big model roast` / `ai tier list` | 前 100 未出现 |

### 根因：`roast` 这个词从未单独出现过

苹果对名称、副标题、关键词做**整词匹配**。`Roastboard` 是**一个词**，用户搜 `roast` 时**不会命中**它。而 v1 的副标题是 `AI personality test & ranks`，关键词字段里也没有 `roast` —— 品牌名的核心语义词在检索层面完全缺失，等于放弃了这个 App 唯一有辨识度的流量入口。

### 修正值（直接替换）

**副标题**（把 roast 变成独立整词，同时覆盖 tier / list）

```
Roast AI models & tier list
```

**关键词**（去掉与副标题重复的 roast / ai / tier / list / model，把 100 字符用在新增词上）

```
personality test,roast generator,chatbot,llm,benchmark,quiz,meme,humor,rank board
```

长度核对：副标题 27/30；关键词 90/100。

### 提交方式

**不需要重新打包**。在 ASC 里基于当前 1.0.0 新建一个版本，只改副标题与关键词（或直接在下一个功能版本里带上），走一次纯元数据审核即可。

### 同时必须知道的限制

新 App、0 评分、0 下载时，关键词命中≠排名靠前。苹果排序里**下载量与转化率权重很高**，所以 v2 修改的预期效果是「进入候选池」，而不是「立刻上首页」。真正决定排名的仍是第一批下载与评分。
