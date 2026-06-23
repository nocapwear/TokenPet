import 'intent.dart';

/// Bubble 文本池 — 按 Intent 分类
const Map<PetIntent, List<String>> bubblePool = {
  PetIntent.greet: [
    '你好呀！',
    '嗨～',
    '又见面了！',
    '今天也要加油哦~',
  ],
  PetIntent.praise: [
    '太棒啦！',
    '继续保持！',
    '今天表现不错！',
    '厉害厉害！',
  ],
  PetIntent.warning: [
    '预算快超啦！',
    '注意 Token 消耗！',
    '今天的费用有点高...',
    '小心预算！',
  ],
  PetIntent.thinking: [
    '让我想想...',
    '稍等一下...',
    '我正在分析...',
    '思考中...',
  ],
  PetIntent.answer: [
    '好的！',
    '明白啦~',
    '了解！',
    '收到~',
  ],
  PetIntent.sleep: [
    '晚安...',
    '休息一下...',
    'zzz...',
  ],
  PetIntent.idle: [
    '',
  ],
  PetIntent.error: [
    '出了点问题...',
    '连接失败了...',
    '稍后重试吧~',
  ],
};
