"""Context Manager - LLM 上下文管理器

管理 LLM 消息历史(OpenAI ModelMessage 格式),提供序列化和滑窗截断。
context.agent 是唯一的"真相源",messages(展示用)可由 action 重放重建。
"""
from typing import Any


class ContextManager:
    """管理 LLM 对话上下文"""

    def __init__(self, initial_history: list[dict[str, Any]] | None = None):
        # OpenAI 格式的消息列表
        self.history: list[dict[str, Any]] = initial_history or []

    def append_user(self, msg: dict[str, Any]) -> None:
        """追加 user 消息(可能是多模态:文本+图片)"""
        self.history.append(msg)

    def append_assistant(self, content: str) -> None:
        """追加 assistant 消息(纯文本)"""
        self.history.append({"role": "assistant", "content": content})

    def to_dict(self) -> dict:
        """序列化为 { agent: [...] } 格式(存入 DB)"""
        return {"agent": self.history}

    @classmethod
    def from_dict(cls, data: dict) -> "ContextManager":
        """从 { agent: [...] } 反序列化"""
        return cls(initial_history=data.get("agent", []))

    def get_messages_with_system(self, system_prompt: str) -> list[dict]:
        """构造完整消息列表(系统消息 + 历史)"""
        return [
            {"role": "system", "content": system_prompt},
            *self.history,
        ]
