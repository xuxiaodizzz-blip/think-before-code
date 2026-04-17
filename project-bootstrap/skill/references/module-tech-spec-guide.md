# 模块技术规格编写指南

> Agent 在 Phase 3 开始前必须读取本文件。

---

## 1. 技术规格结构

每个模块的 Tech Spec 必须覆盖以下 6 项：

| 项 | 内容 | 为什么重要 |
|---|---|---|
| 输入 | 接收什么数据、什么格式、从哪来 | 防止接口不匹配 |
| 输出 | 返回什么数据、什么格式、给谁用 | 防止下游出错 |
| 依赖 | 依赖哪些模块 / 外部服务 | 控制耦合 |
| 状态变化 | 改数据库？改缓存？写文件？ | 防止副作用 |
| 耦合点 | 和哪些模块有数据交换 | 见 §2 |
| 字段风险 | 哪些字段需要额外小心 | 见 §3 |

---

## 2. 耦合分析（重点）

### 耦合类型

| 类型 | 描述 | 风险 | 处理 |
|---|---|---|---|
| 数据耦合 | 共享数据库表或字段 | 高 | 明确所有权：谁读、谁写 |
| 接口耦合 | 通过 API / 函数调用交互 | 中 | 定义接口契约，版本化 |
| 事件耦合 | 通过事件 / 消息交互 | 低 | 事件 schema 文档化 |
| 临时耦合 | 必须按特定顺序执行 | 高 | 显式标注执行顺序 |

### 耦合地图

对当前 Phase 的所有模块，画出交互关系：

```
格式：
[模块A] --{耦合类型: 共享内容}--> [模块B]

示例：
[UserService] --{数据耦合: users 表}--> [AuthService]
[OrderService] --{接口耦合: GET /api/users/:id}--> [UserService]
[PaymentService] --{事件耦合: order.completed}--> [OrderService]
```

### 耦合预警

以下情况需要特别标注（Agent 必须检查）：

- 🔴 两个模块同时写同一张表 → 必须明确写入权限归属，只允许一个模块写
- 🔴 循环依赖（A 调 B，B 也调 A） → 必须重构，引入中间层或事件
- 🟡 一个字段被 3 个以上模块读取 → 考虑是否应该通过 DTO / 事件分发
- 🟡 一个模块的输出是另一个模块的控制信号 → 检查职责是否越界

### 耦合处理决策

| 情况 | 推荐方案 |
|---|---|
| 两个模块需要共享数据 | 一个模块拥有数据，另一个通过接口读取 |
| 两个模块需要同步状态 | 事件驱动：一个发事件，另一个订阅 |
| 多个模块需要同一份配置 | 提取为独立的 config 模块 |
| 前后端需要同一个数据结构 | 定义 DTO / Schema，前后端各自映射 |

---

## 3. 字段风险标注（重点）

### 高风险字段模式

新项目中最常见的字段设计错误：

| 模式 | 描述 | 常见在 | 预防 |
|---|---|---|---|
| 双重身份字段 | 一个字段既是输入又是计算结果 | 价格、数量、状态 | 拆为 `input_xxx` 和 `computed_xxx` |
| 跨层共用字段 | 前端显示和数据库存储同名但含义不同 | 状态值、标签 | 层前缀：`display_status` vs `db_status` |
| 万能 config | 一个 JSON 字段塞所有配置 | 项目初期偷懒 | 按职责拆分：`auth_config`、`render_config` |
| 金额歧义 | 单位不明（分 vs 元 vs USD vs credits） | 计费系统 | 字段名带单位：`price_cents`、`cost_usd` |
| 时间歧义 | 时区不明、精度不明 | 所有时间字段 | 统一 UTC，字段名标注 `_at` 或 `_date` |
| status 万能字段 | 一个 status 承载多个状态维度 | 订单、任务 | 拆为 `payment_status`、`delivery_status` |

### 字段审查流程

对每个模块的数据模型中的字段，逐一检查：

1. **分类** — 属于哪个职责类别？（input / control / computation / display / persistence / billing / audit）
2. **单一职责** — 有没有混杂多个类别？
3. **命名** — 名字能否准确表达含义？避免 `data`、`info`、`config`、`status` 等笼统名
4. **耦合检查** — 有没有被其他模块以不同含义使用？

### 预跑 FIELD_GATE_CHECK

对识别出的高风险字段，在 Phase 3 就预跑 FIELD_GATE_CHECK（Agent OS FIELD_RULES §8）。

输出必须是合法 JSON：

```json
{
  "field": "字段名",
  "location": "model | api_response | dto | config",
  "category": "input | control | computation | display | persistence | billing | audit",
  "single_responsibility": true,
  "name_valid": true,
  "coupling_risk": "none",
  "violations": [],
  "verdict": "PASS"
}
```

任何字段 verdict = `"REDESIGN"` → 该模块 Tech Spec 暂停，先解决字段设计问题。

### 字段风险输出格式

在模块 Tech Spec 中，字段风险部分的格式：

```
| 字段 | 风险类型 | 级别 | 处理方案 |
|---|---|---|---|
| status | 双重身份 | 🔴 高 | 拆为 generation_status (control) + display_status (display) |
| config | 万能 config | 🟡 中 | 拆为 auth_config + render_config |
| amount | 金额歧义 | 🔴 高 | 改名 price_cents，统一存分 |
```

---

## 4. 约束审查（复用 Agent OS 三角色审查）

对每个模块，Agent 必须从三个角色审查：

### 角色 A：架构师
- 这个模块的职责边界清晰吗？
- 和其他模块的耦合方式合理吗？
- 数据流是单向的吗？有没有循环？

### 角色 B：防御性编程
- 每个输入点：空值？超长？格式错？恶意内容？
- 每个外部调用：超时？失败？重试策略？
- 每个状态变更：并发冲突？中断恢复？回滚？
- 每个用户操作：权限检查？频率限制？

### 角色 C：QA
- 正常路径能跑通吗？
- 至少列举 3 个异常场景
- 这个模块出问题会影响哪些其他模块？

**产出格式：**

```
模块：[名称]
约束 1：[边界场景] → [处理方式]
约束 2：[边界场景] → [处理方式]
约束 3：[边界场景] → [处理方式]
```

---

## 5. Tech Spec 质量检查

写完所有模块的 Tech Spec 后自查：

- [ ] 每个模块的 6 项都填写完整
- [ ] 耦合地图覆盖所有模块间交互
- [ ] 没有未处理的 🔴 耦合预警
- [ ] 高风险字段都跑过 FIELD_GATE_CHECK
- [ ] 没有 verdict = REDESIGN 的字段遗留
- [ ] 每个模块至少列举了 3 个约束/边界场景
- [ ] 数据模型中的字段都标注了职责类别
