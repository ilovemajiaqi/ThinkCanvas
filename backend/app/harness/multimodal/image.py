"""Image Processor - 多模态图片处理(D15:压缩到 1024px 最长边)

职责:
1. 加载本地图片(后端存储路径)
2. 压缩到 1024px 最长边(平衡 vision 识别精度与 token 消耗)
3. 转 base64 data URL(OpenAI/Anthropic vision 通用格式)
"""
import base64
import io
import os
from pathlib import Path

from PIL import Image


class ImageProcessor:
    """图片预处理器:压缩 + base64 + vision 格式转换"""

    MAX_SIZE = 1024  # 最长边像素(D15 决策锁)
    QUALITY = 85  # JPEG 压缩质量

    def to_vision_format(self, image_url: str) -> str:
        """转换为 LLM vision 输入格式(data URL)

        Args:
            image_url: 本地文件路径(后端存储路径)

        Returns:
            data:image/jpeg;base64,... 格式的字符串

        Raises:
            FileNotFoundError: 图片不存在
            PIL.UnidentifiedImageError: 图片格式不支持
        """
        # 1. 加载图片
        img = self._load_image(image_url)

        # 2. 压缩(避免超大图导致 token 爆炸)
        img = self._compress(img)

        # 3. 转 base64 data URL
        buf = io.BytesIO()
        img.save(buf, format="JPEG", quality=self.QUALITY)
        b64 = base64.b64encode(buf.getvalue()).decode("ascii")
        return f"data:image/jpeg;base64,{b64}"

    def _load_image(self, image_url: str) -> Image.Image:
        """加载图片(支持本地路径)"""
        path = Path(image_url)
        if not path.is_absolute():
            # 相对路径:基于工作目录解析
            path = Path.cwd() / path

        if not path.exists():
            raise FileNotFoundError(f"Image not found: {path}")

        return Image.open(path)

    def _compress(self, img: Image.Image) -> Image.Image:
        """压缩图片:最长边 ≤ MAX_SIZE,转 RGB"""
        w, h = img.size
        if max(w, h) > self.MAX_SIZE:
            ratio = self.MAX_SIZE / max(w, h)
            new_size = (int(w * ratio), int(h * ratio))
            img = img.resize(new_size, Image.LANCZOS)

        # 统一转 RGB(去除 alpha 通道,JPEG 不支持透明)
        if img.mode != "RGB":
            img = img.convert("RGB")
        return img

    def get_image_size(self, image_url: str) -> tuple[int, int]:
        """获取图片原始尺寸(不加载到内存)"""
        with Image.open(image_url) as img:
            return img.size
