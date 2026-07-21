// 全局配置(D14: 无后端,仅保留 LLM 默认配置)
class AppConfig {
  // LLM 默认配置(BYOK 可覆盖)
  static const String llmDefaultModel = 'gpt-4o-mini';
  static const String llmDefaultBaseUrl = 'https://api.openai.com/v1';
  static const String llmDefaultProvider = 'openai';
}
