"""Agent Runtime - Harness 核心 Agent 运行时

驱动 LLM 调用主循环,协调各子系统:
- provider: LLM 调用(litellm 封装)
- context: 上下文管理(消息历史)
- emitter: action 事件发射
- lifecycle: abort/超时控制
- image_processor: 多模态图片预处理
- parser: Block Parser 状态机

主流程:
1. 拼装多模态 user message(文本 + 图片)
2. 构造完整消息(系统 + 历史)
3. 初始化 block parser
4. 流式调用 LLM,逐 chunk 喂给 parser
5. 回写上下文(assistant 消息)
"""
import asyncio
from typing import Any

from ..llm.provider import LLMProvider
from ..parser.block_parser import BlockParser
from ..multimodal.image import ImageProcessor
from ..prompts.agent import get_system_prompt
from .context import ContextManager
from .emitter import EventEmitter
from .lifecycle import LifecycleManager


class Agent:
    """Harness 核心 Agent 运行时"""

    def __init__(
        self,
        provider: LLMProvider,
        context: ContextManager,
        emitter: EventEmitter,
        lifecycle: LifecycleManager,
        image_processor: ImageProcessor,
    ):
        self.provider = provider
        self.context = context
        self.emitter = emitter
        self.lifecycle = lifecycle
        self.image_processor = image_processor

    async def run(
        self,
        prompt: str,
        resources: list[dict],
        pages: list[dict],
    ) -> None:
        """主运行循环

        Args:
            prompt: 用户文本输入
            resources: 图片资源列表 [{ type: "image", url: str, id: str }]
            pages: 白板页面列表(会被 BlockParser 修改,新增页面)

        Note:
            - 流式 chunk 通过 emitter 广播给订阅者(WS 推送 + message resolver)
            - abort 时保留已生成内容
            - 异常时发射 error action
        """
        # 1. 拼装多模态 user message(文本 + 图片)
        user_msg = self._build_user_message(prompt, resources)
        self.context.append_user(user_msg)

        # 2. 构造完整消息(系统 + 历史)
        messages = self.context.get_messages_with_system(get_system_prompt())

        # 3. 初始化 block parser
        parser = BlockParser(pages, self.emitter.emit)

        # 4. 流式调用 LLM
        full_text = ""
        try:
            async for chunk in self.provider.stream(
                messages=messages,
                signal=self.lifecycle.signal,
            ):
                full_text += chunk
                # 将 chunk 喂给 block parser(包装为 TextAction)
                await parser.handle({"type": "text", "options": {"text": chunk}})

        except asyncio.CancelledError:
            # 用户中止,保留已生成内容
            pass
        except Exception as e:
            # 异常时发射 error action
            await self.emitter.emit({
                "type": "error",
                "options": {"message": str(e)},
            })
            raise
        finally:
            # 发射 end action(通知前端流结束)
            await self.emitter.emit({"type": "end", "options": {}})

        # 5. 回写上下文(assistant 消息)
        if full_text:
            self.context.append_assistant(full_text)

    def _build_user_message(self, prompt: str, resources: list[dict]) -> dict:
        """构造多模态 user message

        无图片:{"role": "user", "content": prompt}
        有图片:{"role": "user", "content": [{type:"text",...}, {type:"image_url",...}]}
        """
        if not resources:
            return {"role": "user", "content": prompt}

        # 多模态:文本 + image_url parts
        parts: list[dict] = [{"type": "text", "text": prompt}]
        for res in resources:
            if res.get("type") == "image":
                try:
                    image_data = self.image_processor.to_vision_format(res["url"])
                    parts.append({
                        "type": "image_url",
                        "image_url": {"url": image_data},
                    })
                except Exception as e:
                    # 图片处理失败,跳过但记录
                    print(f"WARN: Failed to process image {res.get('url')}: {e}")
                    continue
        return {"role": "user", "content": parts}
