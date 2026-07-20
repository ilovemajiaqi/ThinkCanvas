"""Message Resolver - Action → ClientMessage 转换器

对应原 TS: packages/shared/src/message-resolver.ts

职责:
接收 ClientAction / UserAction,转换为 ClientMessage 并 push 到 messages 列表。
messages 是前端展示用的消息列表(不同于 LLM context)。

核心逻辑:
- user-input → UserClientMessage
- text → 追加到最新 AgentClientMessage(无则创建)
- task → 创建 DelayedClientMessage(plan/note/mermaid/ggb),running=true
- task-complete → 找到对应 taskId,running=false,content 更新
- page-create → PageCreateClientMessage
- error → ErrorClientMessage
"""
import uuid
from typing import Awaitable, Callable

from ..core.emitter import EventEmitter
from ...schemas.client_message import is_delayed_message, MessageType


def create_message_resolver(
    get_messages: Callable[[], list[dict]],
    push: Callable[[dict], None],
    uuid_fn: Callable[[], str] = lambda: str(uuid.uuid4()),
) -> Callable[[dict], Awaitable[None]]:
    """创建 message resolver(async,适配 EventEmitter)

    Args:
        get_messages: 获取当前 messages 列表的函数
        push: 追加消息到列表的函数
        uuid_fn: UUID 生成器(可注入便于测试)

    Returns:
        async resolver(action) -> None: 处理 action 并更新 messages
    """

    def find_task_related_message(task_id: str) -> dict | None:
        """查找指定 taskId 的 DelayedMessage"""
        messages = get_messages()
        for msg in messages:
            if is_delayed_message(msg) and msg.get("taskId") == task_id:
                return msg
        return None

    async def resolver(action: dict) -> None:
        action_type = action.get("type")
        messages = get_messages()

        if action_type == "user-input":
            push({
                "type": MessageType.USER,
                "id": uuid_fn(),
                "content": action.get("options", {}).get("prompt", ""),
            })

        elif action_type == "text":
            # 如果上一条不是 agent,创建新 agent 消息
            should_create = not messages or messages[-1].get("type") != MessageType.AGENT
            if should_create:
                push({
                    "type": MessageType.AGENT,
                    "id": uuid_fn(),
                    "content": "",
                })
            # 追加到最新 agent 消息
            if messages:
                messages[-1]["content"] += action.get("options", {}).get("text", "")

        elif action_type == "task":
            task_type = action.get("taskType")
            task_id = action.get("taskId", uuid_fn())
            msg_type = {
                "plan": MessageType.PLAN,
                "note": MessageType.NOTE,
                "mermaid": MessageType.MERMAID,
                "ggb": MessageType.GGB,
            }.get(task_type)
            if msg_type:
                push({
                    "type": msg_type,
                    "id": uuid_fn(),
                    "content": "",
                    "running": True,
                    "taskId": task_id,
                    "page": action.get("page"),
                })

        elif action_type == "task-complete":
            task_id = action.get("taskId")
            task_msg = find_task_related_message(task_id)
            if task_msg:
                task_msg["running"] = False
                task_msg["content"] = action.get("options", {}).get("content", "")

        elif action_type == "page-create":
            page_data = action.get("options", {}).get("page", {})
            push({
                "type": MessageType.PAGE_CREATE,
                "id": uuid_fn(),
                "page": page_data.get("id", ""),
                "title": page_data.get("title", "Untitled"),
            })

        elif action_type == "error":
            push({
                "type": MessageType.ERROR,
                "id": uuid_fn(),
                "error": action.get("options", {}).get("message", "Unknown error"),
            })

        elif action_type == "end":
            # end action 不产生新消息,仅标记结束
            pass

    return resolver


def attach_message_resolver(
    emitter: EventEmitter,
    get_messages: Callable[[], list[dict]],
    push: Callable[[dict], None],
) -> Callable[[dict], Awaitable[None]]:
    """将 message resolver 订阅到 emitter

    Returns:
        async resolver 函数(已订阅,便于测试时单独 await 调用)
    """
    resolver = create_message_resolver(get_messages, push)
    emitter.subscribe(resolver)
    return resolver
