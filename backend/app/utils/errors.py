"""自定义异常(对应原项目 packages/client/src/utils/errors)"""


class ChatIsRunningError(Exception):
    """对话正在运行,拒绝新输入(并发防护)"""

    def __init__(self, chat_id: str):
        self.chat_id = chat_id
        super().__init__(f"Chat {chat_id} is running, cannot accept new input")


class AgentConfigError(Exception):
    """Agent 配置错误(如缺少 apiKey)"""

    def __init__(self, message: str = "Invalid agent configuration"):
        super().__init__(message)


class ChatNotFoundError(Exception):
    """对话不存在"""

    def __init__(self, chat_id: str):
        self.chat_id = chat_id
        super().__init__(f"Chat {chat_id} not found")
