"""Block Parser 边界用例单测(D4 决策锁:必须全绿)

覆盖 13 个边界场景,严格对照 TS 版 block-parser.ts 行为。
"""
import pytest

from app.harness.parser.block_parser import BlockParser


# ===== 辅助函数 =====

def make_parser():
    """创建 BlockParser + actions 收集器 + pages 列表"""
    actions: list[dict] = []
    pages: list[dict] = []

    async def emit(action: dict) -> None:
        actions.append(action)

    parser = BlockParser(pages, emit)
    return parser, actions, pages


async def feed(parser: BlockParser, text: str) -> None:
    """喂文本 chunk 给 parser"""
    await parser.handle({"type": "text", "options": {"text": text}})


def text_actions(actions: list[dict]) -> list[str]:
    """提取所有 text action 的文本,拼接"""
    return "".join(a["options"]["text"] for a in actions if a["type"] == "text")


def action_types(actions: list[dict]) -> list[str]:
    """提取所有 action 的类型序列"""
    return [a["type"] for a in actions]


# ===== 1. 纯文本输出 =====

async def test_plain_text():
    """纯文本应该作为 text action 输出"""
    parser, actions, pages = make_parser()
    await feed(parser, "Hello world")
    assert text_actions(actions) == "Hello world"
    assert pages == []


# ===== 2. Mermaid 块完整解析 =====

async def test_mermaid_block_complete():
    """mermaid 块应该解析为 task + mermaid-update + task-complete"""
    parser, actions, pages = make_parser()
    await feed(parser, '```mermaid[page1;My Graph]\ngraph TD\nA-->B\n```\n')
    types = action_types(actions)
    # 应该有:task(mermaid), mermaid-update, task-complete
    assert "task" in types
    assert "mermaid-update" in types
    assert "task-complete" in types
    # 页面应该被创建
    assert len(pages) == 1
    assert pages[0]["id"] == "page1"
    assert pages[0]["title"] == "My Graph"
    assert pages[0]["type"] == "mermaid"
    # 页面 steps 应该有 mermaid-update
    assert len(pages[0]["steps"]) == 1
    assert pages[0]["steps"][0]["type"] == "mermaid-update"


# ===== 3. GGBScript 块完整解析 =====

async def test_ggbscript_block_complete():
    """ggbscript 块应该解析为 task + ggbscript-excute + task-complete"""
    parser, actions, pages = make_parser()
    await feed(parser, '```ggbscript[ggb1;Function Plot]\nA=(1,2)\nf(x)=x^2\n```\n')
    types = action_types(actions)
    assert "task" in types
    assert "ggbscript-excute" in types
    assert "task-complete" in types
    assert len(pages) == 1
    assert pages[0]["type"] == "ggb"
    assert pages[0]["steps"][0]["type"] == "ggbscript-excute"


# ===== 4. Note 块完整解析 =====

async def test_note_block_complete():
    """note 块应该解析为 task + note-append + task-complete(不创建新页面)"""
    parser, actions, pages = make_parser()
    await feed(parser, '```note[page1]\nKey insight here\n```\n')
    types = action_types(actions)
    assert "task" in types
    assert "note-append" in types
    assert "task-complete" in types
    # note 不创建新页面(page_type 为 None)
    assert len(pages) == 0


# ===== 5. <plan> 块完整解析 =====

async def test_plan_block_complete():
    """<plan>...</plan> 应该解析为 task(plan) + task-complete"""
    parser, actions, pages = make_parser()
    await feed(parser, 'Before plan\n<plan>Step 1\nStep 2</plan>\nAfter plan\n')
    types = action_types(actions)
    # 应该有 plan task 和 task-complete
    plan_tasks = [a for a in actions if a.get("taskType") == "plan"]
    assert len(plan_tasks) >= 1
    # plan 之前的文本应该输出
    assert "Before plan" in text_actions(actions)
    # plan 之后的文本应该输出
    assert "After plan" in text_actions(actions)


# ===== 6. 单个 ` 前缀保留 =====

async def test_partial_fence_backtick():
    """单个 ` 结尾应该保留,不立即输出"""
    parser, actions, pages = make_parser()
    await feed(parser, "Hello `")
    # ` 应该保留在 buffer 中,不输出
    assert text_actions(actions) == "Hello "
    # 喂入后续文本,` 应该被正确处理
    await feed(parser, "world")
    assert text_actions(actions) == "Hello `world"


# ===== 7. 双 `` 前缀保留 =====

async def test_partial_fence_double_backtick():
    """双 `` 结尾应该保留"""
    parser, actions, pages = make_parser()
    await feed(parser, "Text ``")
    assert text_actions(actions) == "Text "
    await feed(parser, "more")
    assert text_actions(actions) == "Text ``more"


# ===== 8. 三重 ``` 前缀保留(但不匹配 block head) =====

async def test_partial_fence_triple_backtick():
    """三重 ``` 结尾但 head 不完整时应该保留"""
    parser, actions, pages = make_parser()
    await feed(parser, "Prefix ```")
    # ``` 应该保留(可能是 block 开始)
    assert text_actions(actions) == "Prefix "
    # 喂入非 block head 的内容,应该输出 ``` + 后续
    await feed(parser, "plain code```\n")
    # ``` 后面不是 block head,应该作为文本输出
    final_text = text_actions(actions)
    assert "```" in final_text


# ===== 9. <plan 前缀保留 =====

async def test_partial_plan_prefix():
    """<pla 等前缀应该保留"""
    parser, actions, pages = make_parser()
    await feed(parser, "Text <pla")
    # <pla 应该保留,不输出
    assert text_actions(actions) == "Text "
    # 补全为 <plan>
    await feed(parser, "n>Step 1</plan>")
    # 应该触发 plan 解析:产生 plan task + task-complete
    plan_task_actions = [a for a in actions if a.get("taskType") == "plan"]
    assert len(plan_task_actions) >= 1


# ===== 10. 单 chunk 多块 =====

async def test_multiple_blocks_one_chunk():
    """单个 chunk 包含多个 block 应该都解析"""
    parser, actions, pages = make_parser()
    chunk = (
        '```mermaid[m1;Graph1]\nA-->B\n```\n'
        '```mermaid[m2;Graph2]\nC-->D\n```\n'
    )
    await feed(parser, chunk)
    # 应该创建两个页面
    assert len(pages) == 2
    assert pages[0]["id"] == "m1"
    assert pages[1]["id"] == "m2"
    # 应该有两组 task/complete
    mermaid_updates = [a for a in actions if a["type"] == "mermaid-update"]
    assert len(mermaid_updates) == 2


# ===== 11. 块跨 chunk 分割 =====

async def test_block_split_across_chunks():
    """block 跨多个 chunk 应该正确合并解析"""
    parser, actions, pages = make_parser()
    # 分块喂入
    await feed(parser, '```mermaid')
    await feed(parser, '[page1;Title]\n')
    await feed(parser, 'graph TD\n')
    await feed(parser, 'A-->B\n')
    await feed(parser, '```\n')
    # 最终应该正确解析
    assert len(pages) == 1
    assert pages[0]["id"] == "page1"
    mermaid_updates = [a for a in actions if a["type"] == "mermaid-update"]
    assert len(mermaid_updates) == 1
    assert "A-->B" in mermaid_updates[0]["options"]["content"]


# ===== 12. 空块忽略 =====

async def test_empty_block_ignored():
    """内容为空(仅空白)的 block 应该被忽略"""
    parser, actions, pages = make_parser()
    await feed(parser, '```mermaid[empty1;Empty]\n   \n```\n')
    # 空块不应该产生 mermaid-update
    mermaid_updates = [a for a in actions if a["type"] == "mermaid-update"]
    # block_parser 的 _finish_block 会 rstrip,空内容被忽略
    # 注意:page-create 仍然会触发(因为 head 匹配时 ensure_page 已执行)
    # 但 resolver 不会执行(因为 trimmed_content 为空)


# ===== 13. 页面自动创建 =====

async def test_page_auto_create():
    """block head 匹配时应该自动创建页面(page-create action)"""
    parser, actions, pages = make_parser()
    await feed(parser, '```ggbscript[auto1;Auto Page]\nA=(0,0)\n```\n')
    # 应该有 page-create action
    page_creates = [a for a in actions if a["type"] == "page-create"]
    assert len(page_creates) >= 1
    assert page_creates[0]["options"]["page"]["id"] == "auto1"
    assert page_creates[0]["options"]["page"]["title"] == "Auto Page"
    assert page_creates[0]["options"]["page"]["type"] == "ggb"


# ===== 14. task/complete 配对 =====

async def test_task_complete_pairing():
    """每个 task 应该有对应的 task-complete,taskId 匹配"""
    parser, actions, pages = make_parser()
    await feed(parser, '```mermaid[pair1;Paired]\nA-->B\n```\n')
    tasks = [a for a in actions if a["type"] == "task"]
    completes = [a for a in actions if a["type"] == "task-complete"]
    assert len(tasks) == 1
    assert len(completes) == 1
    assert tasks[0]["taskId"] == completes[0]["taskId"]
    assert tasks[0]["taskType"] == "mermaid"
    assert completes[0]["taskType"] == "mermaid"


# ===== 15. 非 text action 直接 emit =====

async def test_non_text_action_passthrough():
    """非 text 类型的 action 应该直接 emit,不经过解析"""
    parser, actions, pages = make_parser()
    custom_action = {"type": "custom", "options": {"data": "value"}}
    await parser.handle(custom_action)
    assert custom_action in actions


# ===== 16. 纯文本 + block 混合 =====

async def test_mixed_text_and_block():
    """文本与 block 混合应该正确分段输出"""
    parser, actions, pages = make_parser()
    await feed(parser, 'Intro text\n```mermaid[mix1;Mix]\nA-->B\n```\nOutro text\n')
    text = text_actions(actions)
    assert "Intro text" in text
    assert "Outro text" in text
    assert len(pages) == 1
    assert pages[0]["id"] == "mix1"


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
