"""Resource Router - 本地图片上传与访问

端点:
- POST /resource/image       上传图片(返回相对路径)
- GET  /resource/image/{path}  获取图片
"""
import os

from fastapi import APIRouter, File, HTTPException, UploadFile
from fastapi.responses import FileResponse

from ..utils.storage import storage

router = APIRouter(prefix="/resource", tags=["resource"])


@router.post("/image")
async def upload_image(file: UploadFile = File(...)):
    """上传图片,返回相对路径

    前端用此路径作为 ImageResource.url 传给后端
    """
    # 校验文件类型
    allowed_types = {"image/jpeg", "image/png", "image/webp", "image/gif"}
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file type: {file.content_type}",
        )

    # 读取文件数据
    data = await file.read()

    # 根据类型确定扩展名
    ext_map = {
        "image/jpeg": ".jpg",
        "image/png": ".png",
        "image/webp": ".webp",
        "image/gif": ".gif",
    }
    ext = ext_map.get(file.content_type, ".jpg")

    # 保存到本地存储
    relative_path = storage.save_image(data, ext=ext)

    return {
        "url": relative_path,
        "path": relative_path,
        "type": "image",
    }


@router.get("/image/{path:path}")
async def get_image(path: str):
    """获取图片

    path 是相对路径(如 images/abc123.jpg)
    """
    if not storage.exists(path):
        raise HTTPException(status_code=404, detail="Image not found")

    full_path = storage.get_full_path(path)
    return FileResponse(
        path=str(full_path),
        media_type="image/jpeg",
    )
