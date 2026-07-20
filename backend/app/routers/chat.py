"""Chat Router - REST + WebSocket(D13:WS 首帧传 BYOK)

REST 端点:
- GET    /chat/              列出所有对话
- POST   /chat/              创建新对话
- GET    /chat/{chat_id}     获取对话详情(含 pages/messages/context)
- DELETE /chat/{chat_id}     删除对话
- PATCH  /chat/{chat_id}/title  更新标题

WebSocket 端点:
- WS /chat/{chat_id}/stream  核心流式通道
  - 首帧:前端发送 BYOK 配置 { type: "config", apiKey, baseURL, model, provider }
  - 后续帧:前端发送用户动作 { type: "user-input"/"user-abort", options: {...} }
  - 服务端推送:Agent 产生的 action 流
"""
import asyncio
import json

from fastapi import APIRouter, Depends, HTTPException, WebSocket, WebSocketDisconnect
from sqlalchemy.orm import Session

from ..database import get_db
from ..services.chat_service import ChatService, make_agent_factory
from ..utils.errors import AgentConfigError, ChatIsRunningError, ChatNotFoundError

router = APIRouter(prefix="/chat", tags=["chat"])


# ===== REST 端点 =====

@router.get("/")
async def list_chats(db: Session = Depends(get_db)):
    """列出所有对话(仅元数据,不含 messages/pages)"""
    return ChatService.list_chats(db)


@router.post("/")
async def create_chat(title: str = "New Chat", db: Session = Depends(get_db)):
    """创建新对话"""
    chat = ChatService.create_chat(db, title=title)
    return chat.to_dict(include_data=False)


@router.get("/{chat_id}")
async def get_chat(chat_id: str, db: Session = Depends(get_db)):
    """获取对话详情(含完整 pages/messages/context)"""
    try:
        return ChatService.get_chat(db, chat_id, include_data=True)
    except ChatNotFoundError as e:
        raise HTTPException(status_code=404, detail=str(e))


@router.delete("/{chat_id}")
async def delete_chat(chat_id: str, db: Session = Depends(get_db)):
    """删除对话"""
    if not ChatService.delete_chat(db, chat_id):
        raise HTTPException(status_code=404, detail=f"Chat {chat_id} not found")
    return {"status": "deleted", "id": chat_id}


@router.patch("/{chat_id}/title")
async def update_title(chat_id: str, title: str, db: Session = Depends(get_db)):
    """更新对话标题"""
    try:
        return ChatService.update_title(db, chat_id, title)
    except ChatNotFoundError as e:
        raise HTTPException(status_code=404, detail=str(e))


# ===== WebSocket 端点(★ 核心) =====

@router.websocket("/{chat_id}/stream")
async def chat_stream(ws: WebSocket, chat_id: str):
    """核心 WS 通道:首帧传 BYOK,后续传用户动作

    流程:
    1. 接受 WS 连接
    2. 接收首帧 config(BYOK 配置),校验 apiKey
    3. 创建 agent_factory(闭包 BYOK)
    4. 循环接收用户动作,调用 ChatService.act 处理
    5. 通过 send 回调推送 action 给前端
    """
    await ws.accept()

    # 1. 接收首帧 BYOK 配置(D13:WS 首帧传密钥,非 URL query)
    try:
        config_msg = await ws.receive_json()
    except WebSocketDisconnect:
        return
    except json.JSONDecodeError:
        await ws.close(code=4001, reason="Invalid JSON in first frame")
        return

    if config_msg.get("type") != "config":
        await ws.close(code=4000, reason="First frame must be config message")
        return

    byok = config_msg
    if not byok.get("apiKey"):
        await ws.close(code=4002, reason="Missing apiKey in config")
        return

    # 2. 创建 agent_factory
    try:
        agent_factory = make_agent_factory(byok)
    except AgentConfigError as e:
        await ws.send_json({
            "type": "error",
            "options": {"message": str(e)},
        })
        await ws.close(code=4003, reason=str(e))
        return

    # 3. send 回调:推送 action 给前端
    async def send(action: dict) -> None:
        try:
            await ws.send_json(action)
        except Exception:
            # WS 已关闭,忽略
            pass

    # 4. 循环接收用户动作
    try:
        while True:
            try:
                action = await ws.receive_json()
            except WebSocketDisconnect:
                break
            except json.JSONDecodeError:
                await ws.send_json({
                    "type": "error",
                    "options": {"message": "Invalid JSON"},
                })
                continue

            # 获取 DB session(每个动作独立 session)
            from ..database import SessionLocal
            db = SessionLocal()
            try:
                await ChatService.act(
                    chat_id=chat_id,
                    action=action,
                    send=send,
                    agent_factory=agent_factory,
                    db=db,
                )
            except ChatNotFoundError:
                await ws.send_json({
                    "type": "error",
                    "options": {"message": f"Chat {chat_id} not found"},
                })
            except ChatIsRunningError:
                await ws.send_json({
                    "type": "error",
                    "options": {"message": "Chat is running, please wait"},
                })
            except Exception as e:
                await ws.send_json({
                    "type": "error",
                    "options": {"message": f"Internal error: {e}"},
                })
            finally:
                db.close()

    except WebSocketDisconnect:
        pass
    finally:
        try:
            await ws.close()
        except Exception:
            pass
