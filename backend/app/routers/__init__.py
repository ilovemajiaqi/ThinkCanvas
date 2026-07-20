"""Routers 模块"""
from .chat import router as chat_router
from .resource import router as resource_router

__all__ = ["chat_router", "resource_router"]
