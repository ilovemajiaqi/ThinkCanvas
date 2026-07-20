"""ClientMessage 模型(对应 packages/shared/src/client-message.ts)

用于前端展示的消息列表,由 Action 经 message_resolver 转换而来。
"""
from typing import Any, Literal


# ClientMessage 用 dict 宽松处理(由 message_resolver 保证结构)
# 这里定义类型常量供引用
ClientMessage = dict[str, Any]


# 消息类型常量
class MessageType:
    USER = "user"
    AGENT = "agent"
    PAGE_CREATE = "page-create"
    PLAN = "plan"
    NOTE = "note"
    MERMAID = "mermaid"
    GGB = "ggb"
    ERROR = "error"


def is_delayed_message(message: dict) -> bool:
    """判断是否为 DelayedClientMessage(plan/note/mermaid/ggb)"""
    return "running" in message and "taskId" in message


TASK_MESSAGE_TYPES = {MessageType.PLAN, MessageType.NOTE, MessageType.MERMAID, MessageType.GGB}
