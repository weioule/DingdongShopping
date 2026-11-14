/**
 * 大模型接口配置。
 * 支持任何兼容 OpenAI Chat Completions 协议的服务，例如 DeepSeek、豆包、通义千问。
 * 三项配置任一为空时，AI 助手自动回退到本地规则推荐，不影响演示。
 *
 * 注意：填入真实 Key 后不要提交到仓库，建议只在本地调试时使用。
 */
export class AiModelConfig {
    /** 接口地址，不要以 / 结尾，例如 https://api.deepseek.com/v1 */
    static readonly BASE_URL: string = '';
    /** 服务商提供的 API Key */
    static readonly API_KEY: string = '';
    /** 模型名称，例如 deepseek-chat、doubao-seed-1-6、qwen-plus */
    static readonly MODEL: string = 'deepseek-chat';
    /** 请求超时时间，单位毫秒 */
    static readonly TIMEOUT_MS: number = 20000;
    static isConfigured(): boolean {
        return AiModelConfig.BASE_URL.length > 0 && AiModelConfig.API_KEY.length > 0 &&
            AiModelConfig.MODEL.length > 0;
    }
}
