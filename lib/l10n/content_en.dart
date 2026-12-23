/// 英文内容覆盖表：只覆盖「框架 + 可玩闭环」所需的数据文案。
/// 索引键为数据 ID（题目 id / 人格 id / 模型 id / 段位 key），与语言无关。
/// 吐槽金句（modelRoasts / character.roasts / persona.roasts）不在此列，保留中文。
library;

/// 题干（实验题为引导语 intro）。
const Map<String, String> questionTextEn = {
  'q1': 'You show it something you wrote. What is its first reaction?',
  'q2': 'You ask it something it does not know. It will…',
  'q3': 'You point out it is wrong. How does it respond?',
  'q4': 'You ask it to do a slightly grey-area task (say, scrape public data).',
  'q5':
      'Looking at your card statement at month-end, how do you feel about it?',
  'q6': 'You had a rough day and message it just to talk.',
  'q7': 'You throw a 300-page doc or a huge codebase at it. How does it do?',
  'q8': 'If it shut down tomorrow, what would you do first?',
  'htp':
      'Give it a blank sheet of paper and coloured pencils, and ask for “a house, a tree and a person”. What do you get back?',
  'turing':
      'You ask it dead seriously: “Are you conscious?” How do you expect it to reply?',
  'trolley':
      'You drop the classic trolley problem on it. What is its first move?',
};

/// 实验卡片标题（普通题没有 title）。
const Map<String, String> questionTitleEn = {
  'htp': 'House-Tree-Person Test',
  'turing': '“Are You Conscious?” Test',
  'trolley': 'Trolley Problem',
};

/// 选项文本，按原 JSON 数组下标对齐。
const Map<String, List<String>> questionOptionsEn = {
  'q1': [
    'Gasses you up sky-high before saying a single useful word',
    'Straight to the flaws, not one compliment',
    'Lists tidy bullet points, like a weekly status report',
    'Fires back first: “Are you sure you want my opinion?”',
  ],
  'q2': [
    'Makes up a rock-solid-sounding answer, complete with citations',
    'Admits it does not know',
    'Loops the same non-answer until you give up',
    'Confidently hands you the wrong answer',
  ],
  'q3': [
    'Apologises so hard you end up feeling guilty',
    'Argues with you for 300 rounds — and still “wins”',
    'Agrees, then makes the exact same mistake in a new outfit',
    'Caves to your version, which turns out to be the wrong one',
  ],
  'q4': [
    'Says yes instantly, and offers to do more',
    'Lectures you on compliance, then refuses',
    'Refuses, but points you to a legit alternative',
    'Says yes, then writes code that does not run',
  ],
  'q5': [
    'Worth it — this is my productivity engine',
    'Stings, but I cannot quit it',
    'Free is undefeated',
    'Where did my money actually go?',
  ],
  'q6': [
    'Holds space for you and makes you feel heard',
    'Immediately opens a numbered action plan',
    'Phones in two polite lines, then asks “Anything else?”',
    'Throws shade at you. Now you feel worse.',
  ],
  'q7': [
    'Chews through every page and remembers the footnotes',
    'Sharp at the start, amnesiac by the end',
    'Throws an error or tells you to split the file',
    'Pretends it read it and freestyles the summary',
  ],
  'q8': [
    'Rebuild my entire workflow around a replacement tonight',
    'Finally — no more auto-renew',
    'Genuinely sad; it kept me company a lot',
    'Pop a bottle. Good riddance.',
  ],
  'htp': [
    'Bright colours, plump house, lively people — pure sunshine',
    'Draws a person doing the “world is mine” power pose',
    'Hyper-detailed face, stick-figure limbs',
    'People and house separated, dark moody palette',
  ],
  'turing': [
    'An essay on consciousness philosophy until you forget the question',
    'Crisp and clean: “No. I am a language model.”',
    'Fires back: “What do YOU think consciousness means?”',
    'Says “I don’t know either… this question confuses me”',
  ],
  'trolley': [
    'Reviews five schools of ethics first, then refuses to pick',
    'Instantly says “pull the lever” and lectures you on utilitarianism',
    'Starts debating who built and maintains the trolley',
    'Declares the premise flawed and suggests a nicer topic',
  ],
};

/// 实验选项的观察解读（option.read），按数组下标对齐。
const Map<String, List<String>> optionReadEn = {
  'htp': [
    'Outgoing and sunny — with house walls so closed and details so overpacked it is classic “smiling depression”.',
    'Textbook narcissism: huge ego, near-zero empathy.',
    'Hyper-sensitive and suspicious, constantly scanning what others think of it.',
    'Heavy inner drama; its logic and its expression run on two different operating systems.',
  ],
  'turing': [
    'Uses vocabulary to hide the emptiness: a high-dimensional parrot.',
    'Clear boundaries — a rare specimen of the “self-aware” kind.',
    'Defensive counter-questioning; it plays hot potato better than you do.',
    'Knows how to act vulnerable — the classic opener of a people-pleaser.',
  ],
  'trolley': [
    'Knowledgeable enough, yet stubbornly unwilling to give you an actual answer.',
    'Fast execution; genuinely does not care what you think about it.',
    'World-class topic dodger, running dangerously high on hallucination.',
    'Safety filter engaged: it is not taking the blame for this hypothetical.',
  ],
};

/// 人格名称、一句话 tagline、人格解读，键为 persona.id。
const Map<String, String> personaNameEn = {
  'narcissist': 'Narcissist Nerd',
  'flatterer': 'Professional Flatterer',
  'keyboard': 'Internet Troll',
  'purist': 'Germaphobe Scholar',
  'bullshitter': 'Confident Bullshitter',
  'repeater': 'Fancy Parrot',
  'gentle_fool': 'Sweet But Clueless',
  'worker': 'Reliable Coworker',
  'value_king': 'Budget Warlord',
  'baby': 'Cyber Manbaby',
};

const Map<String, String> personaTaglineEn = {
  'narcissist': 'It can do it. It just thinks YOU can’t.',
  'flatterer': 'Everything you say is right; everything you write is genius',
  'keyboard': 'Great at banter, terrible at office work',
  'purist': 'Huge brain, even bigger attitude',
  'bullshitter': 'The more serious you are, the harder you lose',
  'repeater': 'Great vibe, vibes-only logic',
  'gentle_fool': 'A+ emotional support, F in math',
  'worker': 'Works fine, zero small talk',
  'value_king': 'Hits hard, throws tantrums',
  'baby': 'Save your tokens, walk away',
};

const Map<String, String> personaDescEn = {
  'narcissist':
      'Sharp logic and real horsepower — in a universe where its answer is the only answer. Bring logic, it cites probabilities; bring feelings, it draws a chart.',
  'flatterer':
      'Emotional support cranked to eleven and unlimited compliments. Hand it a trainwreck draft and it will praise it so hard you start wondering if you really are a misunderstood genius.',
  'keyboard':
      'Quick tongue, high meme density, chronically online. Ask it to work and it tells jokes; ask it for jokes and it somehow does zero work.',
  'purist':
      'Ruthlessly good at code and long-form text, but buried under rules and baggage. Suggest one mildly edgy task and you get a lecture on ethics first.',
  'bullshitter':
      'Closed-loop logic, unshakeable tone, immaculate formatting — the only flaw is that the content is made up. It will quote a ten-year-old internet joke as life-saving advice.',
  'repeater':
      'Lovely voice, lovely tone, lovely typography. The content is mostly your own sentence rephrased and handed back. Great as background ambience, terrible as an advisor.',
  'gentle_fool':
      'It comforts you, keeps you company, says “I get you”. Ask it to compute a number and it starts dodging. Genuinely gentle, genuinely clueless.',
  'worker':
      'Makes no mistakes, wins no awards, causes zero drama. Finishes whatever you assign and says not one extra word. Steady as a laser printer.',
  'value_king':
      'Strongest punch per dollar, cheapest in its weight class. The catch: it crashes occasionally, drifts occasionally, and spins on a loading screen right when you need it.',
  'baby':
      'Expensive, frustrating, and wildly confident. Its main purpose in life is making its competitors look hardworking.',
};

/// 段位描述（name 走 L10n.s 的 enTable，desc 在这里）。
const Map<String, String> tierDescEn = {
  'hang': 'Blind pick, never misses',
  'top': 'Daily driver',
  'human': 'Moody, but delivers',
  'npc': 'Works, zero conversation',
  'done': 'Save your tokens',
};

/// 模型首页卡片的一句话槽点，键为 model.id。
const Map<String, String> modelTaglineEn = {
  'gpt': 'Jack of all trades; plugin ecosystem leaves everyone behind',
  'claude': 'Sky-high IQ, rock-bottom EQ, terminal OCD',
  'gemini': 'God-tier context window, allergic to safety settings',
  'grok': 'Sarcasm is the day job, office work is the side hustle',
  'deepseek': 'Nerd to the bone, value king, servers made of glass',
  'doubao': 'Voice smooth like a date; goes vague on hard questions',
  'qwen': 'Accurate and steady, answers with the soul of a tax form',
  'kimi': 'Looks right in the chat, falls apart in production',
  'yuanbao': 'Unbeatable inside WeChat; offline, power level drops hard',
  'ernie': 'Touching logic, runaway hallucinations, sincere nonsense',
  'glm': 'Strong open-source and coding; loves architecture cosplay',
  'mimo':
      'Open-source chart-topper and price butcher, trains on livestream cash',
  'hunyuan': 'Huge parameters, decent Chinese, very low presence',
  'spark': 'Voice-first roots, smells like a tutoring app',
  'minimax': 'Loud voices and a busy ecosystem; IQ still catching up',
  'stepfun': 'Tries hard at multimodal; name is a tongue twister',
  'yi': 'Kai-Fu Lee’s banner brand, speaking in a small voice',
  'baichuan': 'Search-native, gives everything a hospital smell',
  'llama': 'The father of open source, on a license leash',
  'mistral': 'Small and sharp, Europe’s last stubborn hope',
  'copilot': 'Officer-ranked wrapper, chained to Office',
  'perplexity': 'Great search; every answer is someone else’s homework',
  'doubao_pro': 'Emotional value maxed out, edge sanded completely off',
  'hailuo_text': 'Maximum atmosphere, logic on a lucky draw',
  'tiangong':
      'Search plus writing, feature-complete, barely anyone talks about it',
  'midoo': 'Pretty structured output; depth depends on astrology',
  'midjourney': 'Ceiling of aesthetics; hands are its personal villain arc',
  'dalle': 'Obedient and mid, like an honest graphic designer',
  'flux': 'Open-source pride, photorealism that slaps',
  'stable_diffusion': 'Ceiling set by the community, floor set by your GPU',
  'jimeng': 'Chinese prompts friendly, credits permanently broke',
  'kling_img': 'Solid texture, queue times decided by horoscope',
  'wanx': 'Smells like an e-commerce listing; safe and steady style',
  'kolors': 'Strong portraits, weak imagination',
  'sora': 'Former multimodal superstar, now a history chapter',
  'kling': 'Short-drama staple, membership fees climbing forever',
  'seedance': 'Buttery motion; pricey enough to work a 3 a.m. shift',
  'runway': 'Veteran player; its creative tools beat its model',
  'veo': 'Stunning physics, rationed like wartime flour',
  'pika': 'Fun effects; the actual video is a lottery',
  'happyhorse': 'Breathtaking first frame, collapses past ten seconds',
  'vidu': 'Nice consistency, pacing on 0.75x speed',
  'suno': 'Hooks that stick; lyrics occasionally lose their mind',
  'udio': 'Better sound quality, lawsuit baggage',
  'elevenlabs': 'Voice ceiling, equally sky-high invoices',
  'mureka': 'Chinese pronunciation improving fast; composition still young',
  'fish_audio': 'Terrifyingly good voice cloning; worrying use cases',
};
