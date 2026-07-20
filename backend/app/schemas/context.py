"""Context 模型(对应 packages/shared/src/context.ts)"""
from pydantic import BaseModel, Field
from typing import Any


class Context(BaseModel):
    """LLM 上下文,agent 字段存原始 ModelMessage(OpenAI 格式)"""
    agent: list[dict[str, Any]] = Field(default_factory=list)

    model_config = {"extra": "allow"}
