"""Lifecycle Manager - 生命周期管理

管理 Agent 运行时的 abort 信号、超时控制。
对应原 TS 的 AbortController + 流量控制。
"""
import asyncio
from typing import Awaitable, TypeVar

T = TypeVar("T")


class LifecycleManager:
    """Agent 生命周期管理器

    - signal: abort 信号(asyncio.Event),set() 后 LLM 流式迭代停止
    - timeout: 单次 LLM 调用超时阈值(秒)
    """

    def __init__(self, timeout: float = 120.0):
        self.signal: asyncio.Event = asyncio.Event()
        self._timeout: float = timeout
        self._task: asyncio.Task | None = None

    def abort(self) -> None:
        """触发中止信号"""
        self.signal.set()

    def is_aborted(self) -> bool:
        """是否已中止"""
        return self.signal.is_set()

    def reset(self) -> None:
        """重置信号(用于新一轮调用)"""
        self.signal.clear()
        self._task = None

    async def with_timeout(self, coro: Awaitable[T]) -> T:
        """带超时执行协程

        超时抛出 asyncio.TimeoutError,由调用方处理。
        """
        return await asyncio.wait_for(coro, timeout=self._timeout)

    def bind_task(self, task: asyncio.Task) -> None:
        """绑定当前 asyncio Task,便于 cancel"""
        self._task = task

    async def cancel_task(self) -> None:
        """取消绑定的 Task"""
        if self._task and not self._task.done():
            self._task.cancel()
            try:
                await self._task
            except asyncio.CancelledError:
                pass
        self._task = None
