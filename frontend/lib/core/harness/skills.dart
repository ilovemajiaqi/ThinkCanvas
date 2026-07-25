// Skill 注册表(D36):按任务类型注入标准流程提示词,规范不同任务的讲解方式。
// 选择方式:本地关键词/正则匹配(零额外 LLM 调用)。未命中任何 skill → 不注入,零开销。
// 设计约束:不改变 BlockParser 协议,不改变 action 结构,纯提示词级增强。
import 'dart:math';

/// 单个 Skill 定义
class Skill {
  final String name;
  final String description;
  final List<RegExp> triggers;
  final String promptFragment;

  const Skill({
    required this.name,
    required this.description,
    required this.triggers,
    required this.promptFragment,
  });
}

// 注:review(出题讲解)模式由 prompts.dart 的 reviewModePrompt + activeQuestion 锚定专门处理,
// 不在此注册,避免与现有 reviewMode 特殊分支重复注入。

/// 全局 Skill 列表(匹配顺序即优先级;name 唯一)
/// 注:RegExp 非 const,故用 final 而非 const。
final List<Skill> kSkills = [
  Skill(
    name: 'math-solve',
    description: '数学解题:强制验证 + LaTeX + 分步',
    triggers: [
      RegExp('解.{0,4}(题|方程|不等式)'),
      RegExp('求.{0,10}(值|面积|体积|导数|积分|极限)'),
      RegExp('证明'),
      RegExp('计算'),
      RegExp('函数|方程|几何|三角|数列|向量'),
    ],
    promptFragment: r'''
## 数学解题规范(Skill: math-solve)
1. 解题前先在 <plan></plan> 中写出完整思路:理解题意 → 列出已知/未知/约束 → 逐步推导(不跳步)→ 独立验证。
2. 所有数学表达式必须使用 LaTeX:行内用 \(...\),块级用 $$...$$,并保留 \relax{} 前缀。
3. 每题至少做一次独立验证(代入回验 / 另法求解 / 量纲检查 / 特例检验),并把验证过程写入 <plan>。
4. 若验证失败,先定位是理解错(回 Stage U)还是计算错(回 Stage S 修复),修复后再继续,不要硬着头皮往下讲。
''',
  ),
  Skill(
    name: 'diagram',
    description: '画图/流程图:强化 mermaid 规范',
    triggers: [
      RegExp('画.{0,8}(流程图|框架图|思维导图|结构图|示意图|框图)'),
      RegExp('流程'),
      RegExp('mermaid'),
      RegExp('梳理一下'),
    ],
    promptFragment: r'''
## 画图规范(Skill: diagram)
1. 只要用流程/结构/逻辑能更好表达的内容,一律用 mermaid 代码块输出,格式:```mermaid[page-id;page-title]```。
2. mermaid 必须:以 "graph TD"/"flowchart LR" 等显式头部开始;节点 ID 只用 ASCII 字母数字下划线;不使用 HTML 标签;每条边连接到已定义节点;代码块内保持纯 mermaid。
3. 不要用 "end" 作节点 ID(保留关键字),用 endNode/finish 等。
4. 画完后可追加 ```note[page-id]``` 记录关键要点,不要重复整段内容。
''',
  ),
  Skill(
    name: 'knowledge-map',
    description: '知识梳理:结构化框架',
    triggers: [
      RegExp('知识(点|体系|结构|框架)'),
      RegExp('总结'),
      RegExp('归纳'),
      RegExp('梳理'),
      RegExp('提纲'),
    ],
    promptFragment: r'''
## 知识梳理规范(Skill: knowledge-map)
1. 优先用 mermaid 画出知识结构图/层级关系,再配合文字讲解。
2. 讲解按"总-分-总":先给整体框架,再逐层展开,最后串起来。
3. 每个分支用 ```note[page-id]``` 记录该部分核心要点,笔记保持简短。
4. 区分易混淆概念时,用对比说明(相同点/不同点),不要只罗列定义。
''',
  ),
  Skill(
    name: 'physics',
    description: '物理题:建模 + 量纲 + 单位',
    triggers: [
      RegExp('物理'),
      RegExp('力学|运动|加速度|力|能量|功|电|磁'),
      RegExp('牛顿|动量|冲量|频率|波长|电压|电流|电阻'),
    ],
    promptFragment: r'''
## 物理题规范(Skill: physics)
1. 解题前先做物理建模:明确研究对象、受力/过程分析、适用定律/公式。
2. 每个公式涉及的物理量先说明含义与单位,计算过程带单位,最后检查量纲一致。
3. 优先用 mermaid 画受力分析/过程示意图,用 ggbscript 画运动/函数图像辅助。
4. 验证:检查数值数量级是否合理(如速度不会到 10^8 m/s 这种荒谬值)。
''',
  ),
  Skill(
    name: 'study-method',
    description: '学习方法:步骤化建议',
    triggers: [
      RegExp('怎么学'),
      RegExp('如何(学|复习|记忆|提分)'),
      RegExp('学习(方法|计划|技巧)'),
      RegExp('背(诵|记)|记不住'),
    ],
    promptFragment: r'''
## 学习方法规范(Skill: study-method)
1. 给建议时务必具体可执行:给出分步计划(用 mermaid 流程图展示步骤顺序)。
2. 结合认知规律(间隔复习/费曼技巧/主动回忆),说明"为什么这样有效"。
3. 不要泛泛而谈"多练习、多思考",要落到具体的动作与时间安排。
''',
  ),
];

/// 在当前 prompt + 最近历史中匹配命中的 skill(按注册顺序去重)
/// [recentHistory] 取最近的 user 消息参与匹配(复习锚定等需要历史上下文)。
List<Skill> detectSkills(
  String prompt,
  List<Map<String, dynamic>> contextMessages,
) {
  // 拼接匹配文本:当前 prompt + 最近若干条 user 消息(取最后 4 条)
  final recentUsers = <String>[];
  for (final m in contextMessages.reversed) {
    if (m['role'] != 'user') continue;
    final content = m['content'];
    if (content is String && content.isNotEmpty) {
      recentUsers.add(content);
      if (recentUsers.length >= 4) break;
    }
  }
  final haystack = [prompt, ...recentUsers].join('\n');

  final matched = <Skill>[];
  final seen = <String>{};
  for (final skill in kSkills) {
    if (seen.contains(skill.name)) continue;
    for (final re in skill.triggers) {
      if (re.hasMatch(haystack)) {
        matched.add(skill);
        seen.add(skill.name);
        break;
      }
    }
  }
  return matched;
}

/// 组合命中 skill 的提示片段(保持注册顺序;无命中返回空串)
String buildSkillsPrompt(List<Skill> skills) {
  if (skills.isEmpty) return '';
  final buf = StringBuffer();
  for (final s in skills) {
    buf.writeln(s.promptFragment.trim());
    buf.writeln();
  }
  return buf.toString().trimRight();
}

/// 可注入的匹配实现(便于单测固定顺序/数量上限)
List<Skill> detectSkillsWithLimit(
  String prompt,
  List<Map<String, dynamic>> contextMessages, {
  int maxSkills = 3,
}) {
  final matched = detectSkills(prompt, contextMessages);
  return matched.sublist(0, min(matched.length, maxSkills));
}
