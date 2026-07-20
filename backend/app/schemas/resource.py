"""Resource 模型(对应 packages/shared/src/resource.ts)"""
from pydantic import BaseModel


class ImageResource(BaseModel):
    type: str = "image"
    url: str
    id: str


Resource = ImageResource
