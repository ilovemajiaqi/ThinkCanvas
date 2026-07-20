"""LLM Provider - 基于 litellm 的统一封装

对应原项目 packages/agent/src/gateway.ts + Vercel AI SDK streamText
支持 openai / anthropic / deepseek 等 provider(BYOK)
"""
import asyncio
from typing import AsyncIterator

import litellm


# litellm 关闭不必要的日志
litellm.suppress_debug_info = True


class LLMProvider:
    """统一 LLM 调用入口,处理多 provider 差异"""

    def __init__(
        self,
        api_key: str,
        base_url: str | None,
        model: str,
        provider: str,
    ):
        self.api_key = api_key
        self.base_url = base_url
        self.model = self._format_model(model, provider)

    def _format_model(self, model: str, provider: str) -> str:
        """litellm 需要 provider 前缀,如 'openai/gpt-4o', 'anthropic/claude-3'"""
        if "/" in model:
            return model  # 已带前缀
        prefix_map = {
            "openai": "openai",
            "anthropic": "anthropic",
            "deepseek": "deepseek",
        }
        prefix = prefix_map.get(provider, provider)
        return f"{prefix}/{model}"

    async def stream(
        self,
        messages: list[dict],
        signal: asyncio.Event | None = None,
    ) -> AsyncIterator[str]:
        """流式调用,逐 chunk 返回文本

        Args:
            messages: 完整消息列表(含 system)
            signal: 中止信号(Event,set() 后停止迭代)
        """
        response = await litellm.acompletion(
            model=self.model,
            messages=messages,
            api_key=self.api_key,
            api_base=self.base_url,
            stream=True,
        )
        async for chunk in response:
            # 检查中止信号
            if signal and signal.is_set():
                break
            delta = chunk.choices[0].delta.content
            if delta:
                yield delta

    async def generate(self, messages: list[dict]) -> str:
        """非流式调用(用于标题生成)"""
        response = await litellm.acompletion(
            model=self.model,
            messages=messages,
            api_key=self.api_key,
            api_base=self.base_url,
        )
        return response.choices[0].message.content or ""
