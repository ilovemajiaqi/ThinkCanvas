"""Mermaid resolver(对应 packages/agent/src/utils/mermaid.ts)

将 mermaid 块内容转换为 mermaid-update action,push 到 page.steps 并 emit。
"""


async def mermaid_block_resolver(context: dict, emit) -> dict | None:
    """处理 mermaid 块:生成 mermaid-update action"""
    page = context["page"]
    content = context["content"]
    action = {
        "type": "mermaid-update",
        "options": {"content": content},
        "page": page["id"],
    }
    page["steps"].append(action)
    await emit(action)
    return action
