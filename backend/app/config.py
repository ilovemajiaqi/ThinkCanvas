"""应用配置(从 .env 读取)"""
from pathlib import Path
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    # SQLite
    SQLITE_PATH: str = "./data/thinkcanvas.db"

    # 本地文件存储
    STORAGE_PATH: str = "./storage"

    # 默认 LLM 配置(BYOK 优先级更高)
    DEFAULT_MODEL: str = "gpt-4o-mini"
    DEFAULT_PROVIDER: str = "openai"

    # 服务
    PORT: int = 8002
    CORS_ORIGINS: str = "*"

    model_config = {"env_file": ".env", "extra": "ignore"}

    @property
    def sqlite_url(self) -> str:
        # 确保目录存在
        Path(self.SQLITE_PATH).parent.mkdir(parents=True, exist_ok=True)
        return f"sqlite:///{self.SQLITE_PATH}"

    @property
    def cors_origins_list(self) -> list[str]:
        if self.CORS_ORIGINS == "*":
            return ["*"]
        return [o.strip() for o in self.CORS_ORIGINS.split(",")]


settings = Settings()
