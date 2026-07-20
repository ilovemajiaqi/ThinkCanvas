"""Block Parser - 流式块解析状态机(D4 决策锁:逐行复刻 TS 版)

来源: packages/agent/src/utils/block-parser.ts

架构核心:通过状态机解析 LLM 文本流中的特殊代码块:
- ```mermaid[id;title] ... ``` → mermaid-update action
- ```ggbscript[id;title] ... ``` → ggbscript-excute action
- ```note[id] ... ``` → note-append action
- <plan>...</plan> → plan task/complete

状态机: idle → await_head → in_block → idle / idle → in_plan → idle
"""
import re
import uuid
from typing import Callable, Awaitable

from .ggb import ggb_block_resolver
from .mermaid import mermaid_block_resolver
from .note import note_block_resolver


# ===== 正则(与 TS 版完全一致) =====
FENCE_START = '```'
BLOCK_START = re.compile(
    r'```\s*(mermaid|note|ggbscript|geogebra)\s*\[([^\]\s|;]+)(?:;([^\]]+))?\](?:\|([^\n`]+))?[\t ]*(?:\r?\n)?',
    re.MULTILINE,
)
BLOCK_END = re.compile(r'```[\t ]*(?:\r?\n)?', re.MULTILINE)

PLAN_START_TAG = '<plan>'
PLAN_END_TAG = '</plan>'


# ===== Block Resolver 注册表 =====
# 对应原 TS 的 blockResolvers Map
_BLOCK_RESOLVERS = {
    "mermaid": {"resolver": mermaid_block_resolver, "page_type": "mermaid"},
    "note": {"resolver": note_block_resolver, "page_type": None},  # note 不创建新页面
    "ggbscript": {"resolver": ggb_block_resolver, "page_type": "ggb"},
    "geogebra": {"resolver": ggb_block_resolver, "page_type": "ggb"},
}


# ===== 状态枚举 =====
IDLE = "idle"
AWAIT_HEAD = "await_head"
IN_BLOCK = "in_block"
IN_PLAN = "in_plan"


# ===== Emitter 类型 =====
# emit: 接收完整 action dict,广播给订阅者(WS 推送 + message resolver)
# emit_text: 接收纯文本 str,包装为 TextAction 后调用 emit
Emitter = Callable[[dict], Awaitable[None]]
TextEmitter = Callable[[str], Awaitable[None]]


class BlockParser:
    """
    流式块解析器,状态机驱动。

    严格对照 packages/agent/src/utils/block-parser.ts 逐行翻译。
    """

    def __init__(self, pages: list, emit: Emitter):
        """
        Args:
            pages: 白板页面列表(会被修改,新增页面)
            emit: action 发射器(async,接收 action dict)
        """
        self.pages = pages
        self.emit = emit

        # 状态
        self.buffer: str = ""
        self.state: str = IDLE
        self.block_meta: dict | None = None  # { type, page, title? }
        self.current_task_id: str | None = None
        self.plan_task_id: str | None = None
        self.plan_content: str = ""

    async def _emit_text(self, text: str) -> None:
        """输出纯文本(包装为 TextAction)"""
        if not text:
            return
        await self.emit({
            "type": "text",
            "options": {"text": text},
        })

    def _flush_plain_text(self) -> None:
        """
        输出 buffer 中的纯文本,但保留可能的 fence/plan 前缀。

        仅在 state === 'idle' 时保留前缀(避免误输出半个 fence)。
        对应原 TS flushPlainText。
        """
        if not self.buffer or self.block_meta:
            return

        keep_len = 0
        if self.state == IDLE:
            if self.buffer.endswith('``'):
                keep_len = 2
            elif self.buffer.endswith('`'):
                keep_len = 1
            elif self.buffer.endswith('<plan'):
                keep_len = 5
            elif self.buffer.endswith('<pla'):
                keep_len = 4
            elif self.buffer.endswith('<pl'):
                keep_len = 3
            elif self.buffer.endswith('<p'):
                keep_len = 2
            elif self.buffer.endswith('<'):
                keep_len = 1

        text_to_emit = self.buffer[:len(self.buffer) - keep_len]
        kept_text = self.buffer[len(self.buffer) - keep_len:] if keep_len > 0 else ""

        if text_to_emit:
            # 注意:emit_text 是 async,但 _flush_plain_text 在原 TS 中是同步的
            # 这里改为 async(见 _flush_plain_text_async)
            raise NotImplementedError("Use _flush_plain_text_async instead")

    async def _flush_plain_text_async(self) -> None:
        """异步版 flush_plain_text"""
        if not self.buffer or self.block_meta:
            return

        keep_len = 0
        if self.state == IDLE:
            if self.buffer.endswith('``'):
                keep_len = 2
            elif self.buffer.endswith('`'):
                keep_len = 1
            elif self.buffer.endswith('<plan'):
                keep_len = 5
            elif self.buffer.endswith('<pla'):
                keep_len = 4
            elif self.buffer.endswith('<pl'):
                keep_len = 3
            elif self.buffer.endswith('<p'):
                keep_len = 2
            elif self.buffer.endswith('<'):
                keep_len = 1

        text_to_emit = self.buffer[:len(self.buffer) - keep_len]
        kept_text = self.buffer[len(self.buffer) - keep_len:] if keep_len > 0 else ""

        if text_to_emit:
            await self._emit_text(text_to_emit)
        self.buffer = kept_text

    def _ensure_page(self, page_id: str, page_type: str | None, title: str | None = None) -> dict | None:
        """页面不存在则创建并 emit page-create。
        对应原 TS ensurePage。

        Args:
            page_id: 页面唯一标识
            page_type: 页面类型(mermaid/ggb);None 时不创建
            title: 页面标题(可选)
        """
        page = next((p for p in self.pages if p.get("id") == page_id), None)
        if not page_type:
            return page
        if not page:
            page = {
                "id": page_id,
                "title": title or "Untitled",
                "type": page_type,
                "steps": [],
            }
            self.pages.append(page)
            # 注意:page-create 的 emit 是 async,但 _ensure_page 在原 TS 中是同步的
            # 这里通过 _ensure_page_async 处理;同步版仅创建不 emit
            return page
        return page

    async def _ensure_page_async(self, page_id: str, page_type: str | None, title: str | None = None) -> dict | None:
        """异步版 ensure_page(含 emit page-create)"""
        page = next((p for p in self.pages if p.get("id") == page_id), None)
        if not page_type:
            return page
        if not page:
            page = {
                "id": page_id,
                "title": title or "Untitled",
                "type": page_type,
                "steps": [],
            }
            self.pages.append(page)
            await self.emit({
                "type": "page-create",
                "options": {"page": page},
            })
        return page

    async def _emit_start_action(self, block_type: str, page_id: str, task_id: str) -> None:
        """发射 block 开始的 task action。
        对应原 TS emitStartAction。

        note 的 task 带 page 字段;mermaid/ggb 不带。
        """
        if block_type == "note":
            await self.emit({
                "type": "task",
                "taskId": task_id,
                "taskType": "note",
                "options": {"content": ""},
                "page": page_id,
            })
        elif block_type == "mermaid":
            await self.emit({
                "type": "task",
                "taskId": task_id,
                "taskType": "mermaid",
                "options": {"content": ""},
            })
        elif block_type in ("ggbscript", "geogebra"):
            await self.emit({
                "type": "task",
                "taskId": task_id,
                "taskType": "ggb",
                "options": {"content": ""},
            })

    async def _emit_end_action(self, block_type: str, page_id: str, task_id: str, content: str) -> None:
        """发射 block 结束的 task-complete action。
        对应原 TS emitEndAction。

        所有类型的 task-complete 都带 page 字段。
        """
        if block_type == "note":
            await self.emit({
                "type": "task-complete",
                "options": {"content": content},
                "taskId": task_id,
                "taskType": "note",
                "page": page_id,
            })
        elif block_type == "mermaid":
            await self.emit({
                "type": "task-complete",
                "options": {"content": content},
                "taskId": task_id,
                "taskType": "mermaid",
                "page": page_id,
            })
        elif block_type in ("ggbscript", "geogebra"):
            await self.emit({
                "type": "task-complete",
                "options": {"content": content},
                "taskId": task_id,
                "taskType": "ggb",
                "page": page_id,
            })

    async def _finish_block(self, content: str, task_id: str) -> None:
        """完成 block:调用 resolver + emit end action。
        对应原 TS finishBlock。

        注意:resolver 接收 trimmedContent,emit_end_action 接收原始 content(未 trim)。
        """
        if not self.block_meta:
            return
        block = self.block_meta
        trimmed_content = content.rstrip()  # trimEnd

        # 忽略空块
        if len(trimmed_content) == 0:
            self.block_meta = None
            print("WARN: Empty block content, ignored.")
            return

        resolver_info = _BLOCK_RESOLVERS.get(block["type"])
        if not resolver_info:
            self.block_meta = None
            return

        resolver = resolver_info["resolver"]
        page_type = resolver_info["page_type"]

        # 确保页面存在(含 emit page-create)
        page = await self._ensure_page_async(block["page"], page_type, block.get("title"))

        # 调用 resolver(将 action push 到 page.steps 并 emit)
        await resolver({"page": page, "page_id": block["page"], "content": trimmed_content}, self.emit)

        # 发射 task-complete(使用原始 content,非 trimmed)
        await self._emit_end_action(block["type"], block["page"], task_id, content)

        self.block_meta = None

    async def _try_parse_plan(self) -> bool:
        """尝试解析 <plan>...</plan> 块。
        对应原 TS tryParsePlan。

        Returns: True 如果解析到了(应继续循环),False 如果没解析到。
        """
        # 检测 <plan> 开始(idle 状态)
        plan_start_idx = self.buffer.find(PLAN_START_TAG)
        if plan_start_idx != -1 and self.state == IDLE:
            # 输出 <plan> 之前的文本
            if plan_start_idx > 0:
                text_before = self.buffer[:plan_start_idx]
                if text_before:
                    await self._emit_text(text_before)
            # 移除 <plan> 标签
            self.buffer = self.buffer[plan_start_idx + len(PLAN_START_TAG):]
            self.state = IN_PLAN
            self.plan_content = ""
            # 生成 taskId
            self.plan_task_id = str(uuid.uuid4())
            # 发射 plan task action
            await self.emit({
                "type": "task",
                "taskId": self.plan_task_id,
                "taskType": "plan",
            })
            return True

        # 检测 </plan> 结束(in_plan 状态)
        if self.state == IN_PLAN:
            plan_end_idx = self.buffer.find(PLAN_END_TAG)
            if plan_end_idx != -1:
                # 提取 plan 内容
                self.plan_content = self.buffer[:plan_end_idx].strip()
                # 移除 </plan> 标签
                self.buffer = self.buffer[plan_end_idx + len(PLAN_END_TAG):]
                self.state = IDLE
                # 发射 plan-complete
                await self.emit({
                    "type": "task-complete",
                    "options": {"content": self.plan_content},
                    "taskId": self.plan_task_id,
                    "taskType": "plan",
                })
                self.plan_content = ""
                self.plan_task_id = None
                return True

        return False

    async def _try_parse(self) -> None:
        """尝试解析 fence 块(mermaid/note/ggbscript)。
        对应原 TS tryParse。
        """
        if not self.block_meta:
            # 不在 block 内,检测 fence 开始
            fence_idx = self.buffer.find(FENCE_START)
            if fence_idx == -1 and self.state == IDLE:
                await self._flush_plain_text_async()
                return
            # 进入 await_head 状态
            self.state = AWAIT_HEAD

            # 输出 fence 之前的文本
            if fence_idx > 0:
                text_before_fence = self.buffer[:fence_idx]
                if text_before_fence:
                    await self._emit_text(text_before_fence)
                self.buffer = self.buffer[fence_idx:]

            # 匹配 block head(必须从 buffer 开头匹配)
            head_match = BLOCK_START.match(self.buffer)
            if not head_match:
                # head 不完整,检查是否可能是 block head 前缀
                # block head 格式:```(mermaid|note|ggbscript|geogebra)[...
                after_fence = self.buffer[len(FENCE_START):]
                block_head_prefixes = ["mermaid", "note", "ggbscript", "geogebra"]

                # ``` 后面有换行符,说明 ``` 单独一行,不是 block head
                if '\n' in after_fence or '\r' in after_fence:
                    await self._emit_text(FENCE_START)
                    self.buffer = self.buffer[len(FENCE_START):]
                    self.state = IDLE
                    return  # 回到主循环,重新处理剩余 buffer

                # 检查是否是 block head 前缀
                stripped = after_fence.lstrip()
                if not stripped:
                    # ``` 后面没有内容,等待更多(可能是 block head 前奏)
                    return
                could_be_partial = any(
                    p.startswith(stripped) for p in block_head_prefixes
                ) and len(stripped) < 10

                if could_be_partial:
                    # 可能是部分 block head,等待更多内容
                    return

                # 不是 block head 前缀,将 ``` 作为文本输出
                await self._emit_text(FENCE_START)
                self.buffer = self.buffer[len(FENCE_START):]
                self.state = IDLE
                return  # 回到主循环,重新处理剩余 buffer

            # 完整 head 匹配,进入 in_block
            self.state = IN_BLOCK
            prefix = head_match.group(0)  # 整个匹配
            block_type = head_match.group(1)  # mermaid/note/ggbscript/geogebra
            page_id = head_match.group(2)
            title = head_match.group(3)  # 可能为 None

            # 移除已匹配的 head
            self.buffer = self.buffer[len(prefix):]
            self.block_meta = {"type": block_type, "page": page_id, "title": title}

            # 确保页面存在(如果有 resolver info)
            resolver_info = _BLOCK_RESOLVERS.get(block_type)
            if resolver_info:
                await self._ensure_page_async(page_id, resolver_info["page_type"], title)

            # 生成 taskId 并发射 task action
            self.current_task_id = str(uuid.uuid4())
            await self._emit_start_action(block_type, page_id, self.current_task_id)
            return

        # 在 block 内,查找 end fence
        end_idx = self.buffer.find(FENCE_START)
        if end_idx == -1:
            # 还没找到 end fence,等更多内容
            return

        # 找到 end fence
        content = self.buffer[:end_idx]
        tail = self.buffer[end_idx:]
        end_match = BLOCK_END.match(tail)
        if not end_match:
            # end fence 不完整,等更多内容
            return

        # 完整 block 匹配
        self.buffer = tail[end_match.end():]
        await self._finish_block(content, self.current_task_id)
        self.current_task_id = None
        self.state = IDLE

    async def handle(self, action: dict) -> None:
        """处理流式 action。
        对应原 TS handle。

        非 text 类型的 action 直接 emit;text 类型累积到 buffer 并状态机解析。
        """
        if action.get("type") != "text":
            await self.emit(action)
            return

        self.buffer += action["options"]["text"]

        # 循环解析,直到 buffer 不再变化
        while True:
            prev = self.buffer
            # 先尝试 plan 解析
            if await self._try_parse_plan():
                continue
            # 非 in_plan 状态才尝试 fence 解析
            if self.state != IN_PLAN:
                await self._try_parse()
            if self.buffer == prev:
                break

        # idle 状态下 flush 剩余纯文本(保留可能的 fence 前缀)
        if self.state == IDLE:
            await self._flush_plain_text_async()
