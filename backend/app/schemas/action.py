"""Action 协议(对应 packages/shared/src/action.ts)

字段命名保持 camelCase 与原 TS 一致,前后端 JSON 完全对齐无需转换。
"""
from typing import Annotated, Any, Literal, Union
from pydantic import BaseModel, Field
from .page import Page
from .resource import ImageResource


# ===== 基础 Action =====

class Action(BaseModel):
    """Action 基类:type + options + page(可选)"""
    type: str
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None

    model_config = {"extra": "allow"}


class TaskActionMixin(BaseModel):
    """Task 系列 action 的公共字段(taskId + taskType 在顶层)"""
    taskId: str
    taskType: str

    model_config = {"extra": "allow"}


# ===== 基础动作 =====

class TextAction(BaseModel):
    type: Literal["text"]
    options: dict[str, Any]  # { text: str }
    page: str | None = None
    model_config = {"extra": "allow"}


class PageCreateAction(BaseModel):
    type: Literal["page-create"]
    options: dict[str, Any]  # { page: Page }
    page: str | None = None
    model_config = {"extra": "allow"}


class EndAction(BaseModel):
    type: Literal["end"]
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None
    model_config = {"extra": "allow"}


# ===== Task 系列(start) =====

class PlanTaskAction(BaseModel):
    type: Literal["task"]
    taskId: str
    taskType: Literal["plan"]
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None
    model_config = {"extra": "allow"}


class NoteTaskAction(BaseModel):
    type: Literal["task"]
    taskId: str
    taskType: Literal["note"]
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None
    model_config = {"extra": "allow"}


class MermaidTaskAction(BaseModel):
    type: Literal["task"]
    taskId: str
    taskType: Literal["mermaid"]
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None
    model_config = {"extra": "allow"}


class GGBTaskAction(BaseModel):
    type: Literal["task"]
    taskId: str
    taskType: Literal["ggb"]
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None
    model_config = {"extra": "allow"}


# ===== Task 系列(complete) =====

class PlanCompleteAction(BaseModel):
    type: Literal["task-complete"]
    taskId: str
    taskType: Literal["plan"]
    options: dict[str, Any]  # { content: str }
    page: str | None = None
    model_config = {"extra": "allow"}


class NoteCompleteAction(BaseModel):
    type: Literal["task-complete"]
    taskId: str
    taskType: Literal["note"]
    options: dict[str, Any]  # { content: str }
    page: str | None = None
    model_config = {"extra": "allow"}


class MermaidCompleteAction(BaseModel):
    type: Literal["task-complete"]
    taskId: str
    taskType: Literal["mermaid"]
    options: dict[str, Any]  # { content: str }
    page: str | None = None
    model_config = {"extra": "allow"}


class GGBCompleteAction(BaseModel):
    type: Literal["task-complete"]
    taskId: str
    taskType: Literal["ggb"]
    options: dict[str, Any]  # { content: str }
    page: str | None = None
    model_config = {"extra": "allow"}


# ===== 实际数据动作 =====

class NoteAppendAction(BaseModel):
    type: Literal["note-append"]
    options: dict[str, Any]  # { content: str }
    page: str
    model_config = {"extra": "allow"}


class MermaidUpdateAction(BaseModel):
    type: Literal["mermaid-update"]
    options: dict[str, Any]  # { content: str }
    page: str
    model_config = {"extra": "allow"}


class GGBScriptExcuteAction(BaseModel):
    type: Literal["ggbscript-excute"]
    options: dict[str, Any]  # { content: str }
    page: str
    model_config = {"extra": "allow"}


# ===== ClientAction 联合类型 =====
# 注意:由于 task/task-complete 的 taskType 是动态的,实际运行时用宽松 dict 处理
# 这里定义联合类型主要用于文档和校验,实际 WS 传输用 dict
ClientAction = dict[str, Any]  # 宽松处理,由 block_parser 保证结构正确


# ===== 用户动作 =====

class UserInputAction(BaseModel):
    type: Literal["user-input"]
    options: dict[str, Any]  # { prompt: str, resources: list[ImageResource] }
    page: str | None = None
    model_config = {"extra": "allow"}


class UserAbortAction(BaseModel):
    type: Literal["user-abort"]
    options: dict[str, Any] = Field(default_factory=dict)
    page: str | None = None
    model_config = {"extra": "allow"}


UserAction = dict[str, Any]  # 宽松处理
