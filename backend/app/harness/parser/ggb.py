"""GGBScript resolver(对应 packages/agent/src/utils/ggb.ts)

将 GGBScript 块内容转换为 ggbscript-excute action,push 到 page.steps 并 emit。
"""


async def ggb_block_resolver(context: dict, emit) -> dict | None:
    """处理 GGBScript 块:生成 ggbscript-excute action

    Args:
        context: { page: dict, content: str }
        emit: async callable,接收 action dict
    """
    page = context["page"]
    content = context["content"]
    action = {
        "type": "ggbscript-excute",
        "options": {"content": content},
        "page": page["id"],
    }
    page["steps"].append(action)
    await emit(action)
    return action
