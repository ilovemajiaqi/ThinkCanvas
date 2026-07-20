"""本地文件存储(替代 S3,用于移动端本地部署)

职责:
- 保存上传的图片到本地 storage 目录
- 生成唯一文件名(避免冲突)
- 返回相对路径供 URL 访问
"""
import uuid
from pathlib import Path

from ..config import settings


class LocalStorage:
    """本地文件存储"""

    def __init__(self, base_path: str | None = None):
        self.base_path = Path(base_path or settings.STORAGE_PATH)
        self.base_path.mkdir(parents=True, exist_ok=True)

    def save_image(self, data: bytes, ext: str = ".jpg") -> str:
        """保存图片,返回相对路径

        Args:
            data: 图片二进制数据
            ext: 文件扩展名(含点,如 .jpg / .png)

        Returns:
            相对路径(如 images/abc123.jpg),供 /resource/image/{path} 访问
        """
        images_dir = self.base_path / "images"
        images_dir.mkdir(parents=True, exist_ok=True)

        filename = f"{uuid.uuid4().hex}{ext}"
        filepath = images_dir / filename
        filepath.write_bytes(data)

        # 返回相对路径(用于 URL)
        return f"images/{filename}"

    def get_full_path(self, relative_path: str) -> Path:
        """获取相对路径对应的绝对路径"""
        return self.base_path / relative_path

    def exists(self, relative_path: str) -> bool:
        """检查文件是否存在"""
        return self.get_full_path(relative_path).exists()

    def delete(self, relative_path: str) -> bool:
        """删除文件,返回是否成功"""
        path = self.get_full_path(relative_path)
        if path.exists():
            path.unlink()
            return True
        return False


# 全局单例
storage = LocalStorage()
