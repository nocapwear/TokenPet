/// AI / 业务层只发送 Intent，不直接控制 Emotion / Motion / Bubble
enum PetIntent {
  greet,      // 打招呼
  praise,     // 表扬
  warning,    // 警告
  thinking,   // 思考中
  answer,     // 回答
  sleep,      // 休眠
  idle,       // 待机
  error,      // 出错
}
