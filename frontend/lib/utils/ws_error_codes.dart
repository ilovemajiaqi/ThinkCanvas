// WS 错误码常量(D17: 严格对照后端 routers/chat.py 的 close code)
// 后端关闭码:4000-4003
class WsErrorCodes {
  WsErrorCodes._();

  // 首帧非 config
  static const int notConfig = 4000;

  // JSON 解析失败
  static const int invalidJson = 4001;

  // 缺 apiKey
  static const int missingApiKey = 4002;

  // AgentConfigError(如 provider 不支持)
  static const int agentConfigError = 4003;

  /// 错误码转可读消息
  static String message(int code) {
    switch (code) {
      case notConfig:
        return '连接握手失败:首帧应为 config 配置';
      case invalidJson:
        return '连接握手失败:JSON 格式错误';
      case missingApiKey:
        return '连接握手失败:缺少 API Key,请先在设置中配置';
      case agentConfigError:
        return 'Agent 配置错误,请检查 API Key 或 Provider 设置';
      default:
        return '连接异常关闭($code)';
    }
  }

  /// 是否是配置错误(不可重连)
  static bool isConfigError(int code) {
    return code >= 4000 && code <= 4003;
  }
}
