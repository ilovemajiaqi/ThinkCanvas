"""Chat 表 ORM(单表 + JSON 字段,对应原项目 packages/db/src/chat.ts)"""
import uuid
from datetime import datetime
from sqlalchemy import Column, String, Text, DateTime
from sqlalchemy.dialects.sqlite import JSON
from ..database import Base


def _gen_uuid() -> str:
    return str(uuid.uuid4())


def _default_context() -> dict:
    return {"agent": []}


class Chat(Base):
    """单表存储所有对话数据。
    - pages: list[Page],白板页面(含 steps 历史)
    - messages: list[ClientMessage],展示用消息列表
    - context: { agent: list[ModelMessage] },LLM 上下文(真相源)
    - status: pending / running / completed / failed
    """
    __tablename__ = "chat"

    id = Column(String, primary_key=True, default=_gen_uuid)
    title = Column(String, nullable=False, default="New Chat")
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # JSON 字段(SQLite 实际存为 TEXT)
    pages = Column(JSON, nullable=False, default=list)
    messages = Column(JSON, nullable=False, default=list)
    context = Column(JSON, nullable=False, default=_default_context)

    status = Column(String, nullable=False, default="pending")

    def to_dict(self, include_data: bool = True) -> dict:
        """序列化为字典。
        include_data=False 时仅返回元数据(用于列表查询)
        """
        result = {
            "id": self.id,
            "title": self.title,
            "createdAt": self.created_at.isoformat() if self.created_at else None,
            "updatedAt": self.updated_at.isoformat() if self.updated_at else None,
            "status": self.status,
        }
        if include_data:
            result["pages"] = self.pages or []
            result["messages"] = self.messages or []
            result["context"] = self.context or {"agent": []}
        return result
