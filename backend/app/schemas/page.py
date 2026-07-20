"""Page 模型(对应 packages/shared/src/page.ts)"""
from enum import Enum
from pydantic import BaseModel
from typing import Any


class PageType(str, Enum):
    MERMAID = "mermaid"
    GGB = "ggb"


class BasePage(BaseModel):
    """白板页面,含 steps 历史用于状态恢复"""
    id: str
    title: str
    type: str
    steps: list[dict[str, Any]] = []

    model_config = {"extra": "allow"}


class Page(BasePage):
    """Page 类型,允许 mermaid / ggb 等"""
    pass
