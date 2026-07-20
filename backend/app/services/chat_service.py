"""Chat Service - 对话服务层

职责:
1. 管理 Chat 的内存状态(context / messages / pages / status / lifecycle)
2. 处理用户动作(user-input / user-abort),驱动 Agent 运行时
3. 并发防护(status=running 拒绝新输入)
4. abort 时保存已生成内容
5. 持久化到 SQLite

关键设计:
- ChatService 是无状态工具类,每次调用从 DB 加载 chat 数据
- agent_factory 由路由层注入(因为 BYOK 配置每次不同)
- send 回调用于推送 action 给前端(WS)
"""
import asyncio
from typing import Any, Awaitable, Callable

from sqlalchemy.orm import Session

from ..harness.core.agent import Agent
from ..harness.core.context import ContextManager
from ..harness.core.emitter import EventEmitter
from ..harness.core.lifecycle import LifecycleManager
from ..harness.llm.provider import LLMProvider
from ..harness.multimodal.image import ImageProcessor
from ..harness.resolvers.message_resolver import attach_message_resolver
from ..models.chat import Chat
from ..utils.errors import AgentConfigError, ChatIsRunningError, ChatNotFoundError


# 类型别名
SendFn = Callable[[dict], Awaitable[None]]
AgentFactory = Callable[
    [EventEmitter, LifecycleManager, ContextManager, ImageProcessor],
    Agent,
]


class ChatService:
    """对话服务:处理用户动作,驱动 Agent"""

    @staticmethod
    async def act(
        chat_id: str,
        action: dict,
        send: SendFn,
        agent_factory: AgentFactory,
        db: Session,
    ) -> None:
        """处理用户动作,驱动 Agent 运行

        Args:
            chat_id: 对话 ID
            action: 用户动作(user-input / user-abort)
            send: 推送 action 给前端的回调
            agent_factory: 创建 Agent 实例的工厂(已闭包 BYOK 配置)
            db: 数据库 session

        Raises:
            ChatNotFoundError: 对话不存在
            ChatIsRunningError: 对话正在运行
            AgentConfigError: Agent 配置错误
        """
        # 1. 加载对话
        chat = db.query(Chat).filter(Chat.id == chat_id).first()
        if not chat:
            raise ChatNotFoundError(chat_id)

        action_type = action.get("type")

        # 2. 处理 user-abort:仅标记,实际 abort 由 WS 层的 lifecycle 处理
        if action_type == "user-abort":
            chat.status = "pending"
            db.commit()
            return

        # 3. 处理 user-input
        if action_type != "user-input":
            return  # 忽略未知动作

        # 并发防护
        if chat.status == "running":
            raise ChatIsRunningError(chat_id)

        # 4. 提取用户输入
        options = action.get("options", {})
        prompt = options.get("prompt", "")
        resources = options.get("resources", [])

        # 5. 从 DB 恢复内存状态
        pages: list[dict] = list(chat.pages or [])
        messages: list[dict] = list(chat.messages or [])
        context_data = chat.context or {"agent": []}

        # 6. 构造 Harness 组件
        emitter = EventEmitter()
        context_manager = ContextManager.from_dict(context_data)
        lifecycle = LifecycleManager(timeout=120.0)
        image_processor = ImageProcessor()

        # 订阅 message resolver(更新 messages 列表)
        attach_message_resolver(emitter, lambda: messages, messages.append)

        # 订阅 send 回调(推送 action 给前端)
        emitter.subscribe(send)

        # 7. 创建 Agent(通过工厂注入 BYOK 配置 + context/image_processor)
        agent = agent_factory(emitter, lifecycle, context_manager, image_processor)

        # 8. 标记为 running
        chat.status = "running"
        db.commit()

        # 9. 发射 user-input action(触发 message resolver 创建 user 消息)
        await emitter.emit(action)

        # 10. 运行 Agent
        try:
            await agent.run(prompt, resources, pages)
        except asyncio.CancelledError:
            # 用户中止,保留已生成内容
            pass
        except Exception as e:
            # 异常:发射 error action
            await emitter.emit({
                "type": "error",
                "options": {"message": str(e)},
            })
        finally:
            # 11. 持久化到 DB
            chat.pages = pages
            chat.messages = messages
            chat.context = context_manager.to_dict()
            chat.status = "pending"
            db.commit()

    @staticmethod
    def create_chat(db: Session, title: str = "New Chat") -> Chat:
        """创建新对话"""
        chat = Chat(title=title)
        db.add(chat)
        db.commit()
        db.refresh(chat)
        return chat

    @staticmethod
    def get_chat(db: Session, chat_id: str, include_data: bool = True) -> dict:
        """获取对话(返回 dict)"""
        chat = db.query(Chat).filter(Chat.id == chat_id).first()
        if not chat:
            raise ChatNotFoundError(chat_id)
        return chat.to_dict(include_data=include_data)

    @staticmethod
    def list_chats(db: Session) -> list[dict]:
        """列出所有对话(仅元数据)"""
        chats = db.query(Chat).order_by(Chat.updated_at.desc()).all()
        return [c.to_dict(include_data=False) for c in chats]

    @staticmethod
    def delete_chat(db: Session, chat_id: str) -> bool:
        """删除对话"""
        chat = db.query(Chat).filter(Chat.id == chat_id).first()
        if not chat:
            return False
        db.delete(chat)
        db.commit()
        return True

    @staticmethod
    def update_title(db: Session, chat_id: str, title: str) -> dict:
        """更新对话标题"""
        chat = db.query(Chat).filter(Chat.id == chat_id).first()
        if not chat:
            raise ChatNotFoundError(chat_id)
        chat.title = title
        db.commit()
        db.refresh(chat)
        return chat.to_dict(include_data=False)


def make_agent_factory(byok: dict) -> AgentFactory:
    """创建 Agent 工厂(闭包捕获 BYOK 配置)

    Args:
        byok: BYOK 配置 { apiKey, baseURL, model, provider }

    Returns:
        agent_factory(emitter, lifecycle, context_manager, image_processor) -> Agent
    """
    api_key = byok.get("apiKey", "")
    base_url = byok.get("baseURL") or None
    model = byok.get("model", "gpt-4o-mini")
    provider = byok.get("provider", "openai")

    if not api_key:
        raise AgentConfigError("Missing apiKey in BYOK config")

    def factory(
        emitter: EventEmitter,
        lifecycle: LifecycleManager,
        context_manager: ContextManager,
        image_processor: ImageProcessor,
    ) -> Agent:
        provider_obj = LLMProvider(
            api_key=api_key,
            base_url=base_url,
            model=model,
            provider=provider,
        )
        return Agent(
            provider=provider_obj,
            context=context_manager,
            emitter=emitter,
            lifecycle=lifecycle,
            image_processor=image_processor,
        )

    return factory
