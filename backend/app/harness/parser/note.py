"""Note resolver(对应 packages/agent/src/utils/note.ts)

将 note 块内容转换为 note-append action,push 到 page.steps 并 emit。
note 不创建新页面(page_type=None),但需要关联到现有页面。
若页面不存在,note 仍会 emit,但不 push 到 steps。
"""


async def note_block_resolver(context: dict, emit) -> dict | None:
    """处理 note 块:生成 note-append action

    Args:
        context: { page: dict | None, page_id: str, content: str }
            page: 关联的页面对象(可能为 None,note 不创建新页面)
            page_id: 页面 ID 字符串(block_meta.page)
            content: note 内容
        emit: async callable
    """
    page = context.get("page")
    page_id = context.get("page_id") or (page["id"] if page else "unknown")
    content = context["content"]
    action = {
        "type": "note-append",
        "options": {"content": content},
        "page": page_id,
    }
    if page:
        page["steps"].append(action)
    await emit(action)
    return action
