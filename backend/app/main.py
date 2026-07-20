"""FastAPI 入口

Phase 1: 最小可运行版本(健康检查 + 建表)
Phase 3: 挂载 chat / resource 路由
"""
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import settings
from .database import Base, engine
from .routers import chat_router, resource_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    """应用生命周期:启动时建表"""
    Base.metadata.create_all(engine)
    yield


app = FastAPI(
    title="ThinkCanvas Backend",
    description="AI tutor with digital whiteboard - mobile backend",
    version="0.1.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 挂载路由
app.include_router(chat_router)
app.include_router(resource_router)


@app.get("/health")
async def health():
    """健康检查"""
    return {"status": "ok", "service": "thinkcanvas-backend"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=settings.PORT,
        reload=True,
    )
