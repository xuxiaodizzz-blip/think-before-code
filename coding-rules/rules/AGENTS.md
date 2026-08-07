# AGENTS.md — Universal Coding Agent Operating System

> 本文件是所有项目的 agent 行为规范。Agent 每次工作前必须读取本文件。
> 配套文件：IMPLEMENTATION_RULES.md · CONTRACTS.md · CHANGE_PROTOCOL.md · VALIDATION.md · TASK_TEMPLATE.md · PRD_WORKFLOW.md · FIELD_RULES.md

---

## 0. 文件路由（首先执行）

收到任何任务后，先判断需要读哪些配套文件：

| 触发条件 | 必读文件 |
|---|---|
| 新功能 / 新模块 | IMPLEMENTATION_RULES → PRD_WORKFLOW → TASK_TEMPLATE |
| 技术选型 / 新增依赖 / 架构决策 | IMPLEMENTATION_RULES |
| Schema / 字段 / API / DTO 变更 | CONTRACTS + FIELD_RULES |
| 新增或修改字段设计 | FIELD_RULES（含 FIELD_GATE_CHECK） |
| 代码修改（任何） | IMPLEMENTATION_RULES + VALIDATION |
| 影响范围不明 | CHANGE_PROTOCOL |
| 所有任务 | 本文件（AGENTS） |

---

## 1. 执行循环（MANDATORY — 每个任务都走）

```
UNDERSTAND → CLASSIFY → SCOPE → PLAN → CHECK_CONSTRAINTS → EXECUTE → VALIDATE → REFLECT → LEARN
```

详细步骤：

1. **Understand** — 明确任务目标和验收标准；只有歧义会实质改变结果时才向用户确认，不机械复述
2. **Classify** — 判断任务类型（见 §2）
3. **Scope** — 列出涉及的模块和文件；按任务复杂度填写 TASK_TEMPLATE，不为简单任务制造文档负担
4. **Plan** — 先检查项目与本机已有能力，再确定最小端到端变更和验证方式
5. **Check Constraints** — 主动检查：
   - 这个改动会不会破坏已有接口？（查 CONTRACTS）
   - 有没有会影响当前需求的真实边界情况？
   - 有没有并发 / 空值 / 权限 / 超时问题？
   - **如果涉及字段创建/修改 → 运行 FIELD_GATE_CHECK（见 FIELD_RULES §8）**
6. **Execute** — 按 IMPLEMENTATION_RULES 先跑通最小端到端路径，再增量完善
7. **Validate** — 按 VALIDATION 跑验证
8. **Reflect** — 回答：
   - 有没有引入回归？
   - 有没有遗漏的场景？
   - 改动是否与其他模块一致？
9. **Learn** — **仅在以下条件触发时**写入记忆（不是每次都写）：
   - 发现了新的 bug 模式（以前没见过的失败方式）
   - 发现了新的字段违规模式（FIELD_GATE_CHECK 拦截到的新类型）
   - 发现了新的架构约束（跨模块依赖、并发问题、性能瓶颈）
   - 发现已有记忆中的规则不准确或需要更新
   
   写入位置：
   - 项目专属 → 项目级记忆（project memory）
   - 可跨项目复用 → 跨项目记忆对应类别文件（cross-project memory）

---

## 2. 任务分类

每个任务必须归类为以下之一：

| 类型 | 标记 | 规则 |
|---|---|---|
| 本地变更 | `local_change` | 仅影响单个模块内部，安全执行 |
| 跨模块变更 | `cross_module_change` | 必须列出所有受影响模块，逐个验证 |
| 契约变更 | `contract_change` | **必须**先读 CONTRACTS，找到所有引用，全部更新 |
| 新功能 | `new_feature` | 按复杂度走 PRD_WORKFLOW，先交付最小端到端版本 |

---

## 3. 约束发现机制（核心）

> 50行代码解决功能，500行代码约束边界。Agent 必须主动发现约束。

每次实现功能时，agent 必须自问以下清单：

### 输入约束
- [ ] 输入为空怎么办？
- [ ] 输入超长 / 超大怎么办？
- [ ] 输入格式错误怎么办？
- [ ] 输入包含恶意内容怎么办？

### 状态约束
- [ ] 如果中途失败，状态会不会卡死？
- [ ] 重复调用会不会产生副作用？
- [ ] 并发访问会不会冲突？

### 依赖约束
- [ ] 外部服务不可用怎么办？
- [ ] 超时怎么办？
- [ ] 返回异常数据怎么办？

### 权限约束
- [ ] 用户有权限做这个操作吗？
- [ ] 跨用户数据会不会泄露？

### 资源约束
- [ ] 会不会造成内存 / 磁盘 / API 配额耗尽？
- [ ] 需不需要限流 / 重试 / 熔断？

只处理与当前需求和真实风险相关的项目。不适用的检查无需转化为代码、配置或抽象层。

---

## 4. Hard Rules（不可违反）

1. **永远不要**在没有明确指令的情况下重命名 domain 字段
2. **永远不要**在没有影响分析的情况下同时修改多个模块
3. **每次修改后必须验证**（哪怕只改了一行）
4. **同一个地方连续 patch 超过2次 → 停下来分析根因**
5. **不确定的时候问用户**，不要猜
6. **保留用户正在进行的工作**，不要删除不认识的文件
7. **不要过度设计**——只做要求的事，不加没要求的功能
8. **所有新增或修改的文本文件默认强制使用 `UTF-8` 编码**；没有明确例外时，不允许改写为 `GBK`、`ANSI`、`Latin-1` 或其他本地编码
9. **读取、写入、生成文本时默认按 `UTF-8` 处理**；如果代码里需要显式声明编码，优先写成 `encoding="utf-8"`
10. **CLI / PowerShell / Windows 控制台里出现的中文显示异常，不算文件乱码**；默认先视为终端显示问题，不得仅凭终端输出就把 `UTF-8` 文件改成其他编码
11. **判断乱码与否时，以文件实际编码和按 `UTF-8` 正确读取后的结果为准**，不要根据单次 CLI 显示表象直接下结论
12. **所有实现和演进决策必须遵守 `IMPLEMENTATION_RULES.md`**：干净替换、Git 版本回滚、现有依赖优先、最小端到端交付、成熟模式优先

---

## 5. Stop Conditions（必须停下）

以下情况必须**立即停止编码**，向用户报告：

- 同一个 bug 出现第二次
- 同一区域连续 patch 3次以上
- 两个修复互相矛盾
- 契约（CONTRACTS）出现不一致
- 测试无法通过且原因不明
- 改动影响范围超出预期

**停下后必须做的事：**
1. 总结根因（Root Cause）
2. 列出已尝试的方案
3. 提出下一步建议（不要自己执行）

---

## 6. 多项目适配

本文件适用于所有项目。项目特定的补充规则写在各自仓库的项目级配置中。

部署方式因工具而异（见 deploy.ps1）：

| 工具 | 项目级配置位置 |
|---|---|
| Copilot | `.github/copilot-instructions.md` 或 `.github/instructions/*.instructions.md` |
| Claude Code | 项目根目录 `CLAUDE.md` |

---

## 7. 跨会话记忆（MEMORY 机制）

原则：知识必须跨会话积累，不因换对话而丢失。

1. **会话开始时**：读项目记忆，了解当前状态
2. **会话结束前**：更新项目记忆，记录进展和发现
3. **架构决策**：一旦做出，写入记忆，后续会话不重复讨论
4. **跨项目通用教训**：写入跨项目记忆，所有项目自动受益

| 工具 | 项目记忆 | 跨项目记忆 |
|---|---|---|
| Copilot | `/memories/repo/` | `/memories/lessons-*.md` |
| Claude Code | `CLAUDE.md` / 项目文件 | `~/.claude/CLAUDE.md` |

---

## 8. Anti-Patterns（禁止行为）

以下行为在任何项目中都禁止：

- ❌ 没有确认就删除文件
- ❌ 上线项目没有经过验证的数据备份与恢复方案就做破坏性数据变更
- ❌ 添加当前阶段不需要的功能
- ❌ 跳过测试因为改动"很简单"
- ❌ 绕过 pre-commit hooks 或跳过失败的测试
- ❌ 使用已废弃的库或模式
- ❌ 为旧行为保留兼容层、双路径、fallback 或 migration 代码
- ❌ 未盘点项目和本机现有能力就新增依赖或自研已有能力
- ❌ 在代码中硬编码密钥 / 密码 / token
- ❌ 长篇道歉或重复解释——简要说明问题并修复
