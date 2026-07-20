"""Event Emitter - 事件发射器

统一 action 事件发射,支持多订阅者。
agent 产生的每个 action 通过 emitter 广播:
- 订阅者1: message_resolver(更新内存 messages)
- 订阅者2: WS 发送器(推送给前端)
"""
from typing import Callable, Awaitable


class EventEmitter:
    """异步事件发射器,支持多订阅者"""

    def __init__(self):
        self._subscribers: list[Callable[[dict], Awaitable[None]]] = []

    def subscribe(self, callback: Callable[[dict], Awaitable[None]]) -> None:
        """订阅 action 事件"""
        self._subscribers.append(callback)

    async def emit(self, action: dict) -> None:
        """广播 action 给所有订阅者"""
        for cb in self._subscribers:
            await cb(action)

    def clear(self) -> None:
        """清空订阅者"""
        self._subscribers.clear()
