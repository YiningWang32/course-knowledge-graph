# 课程知识图谱社区系统

信息组织大作业 —— 以课程为核心的知识图谱 Web 系统。

## 一、项目结构

```
├── 本体说明文档.md            # 本体设计文档（类图 + 文字描述）
├── 信息组织本体.owl            # OWL 本体文件（Turtle 格式，可用 Protégé 打开）
├── 报告.docx                  # 项目报告
├── 总节点表.csv                # 67 个节点原始数据
├── 总边表.csv                  # 120 条边原始数据
├── neo4j/
│   └── init.cypher             # Neo4j 一键初始化脚本（全部节点 + 关系 + 索引）
├── mysql/
│   └── schema.sql              # MySQL 建表 + 3 个虚拟用户 + 初始数据
├── backend/                    # Flask 后端（同时托管前端静态文件）
│   ├── app.py                  # 应用入口（所有路由）
│   ├── config.py               # 数据库连接配置
│   ├── neo4j_connector.py      # Neo4j 查询封装
│   └── requirements.txt        # Python 依赖
├── frontend/                   # 前端页面（由 Flask 直接托管）
│   ├── index.html              # 主页（课程列表）
│   ├── login.html              # 登录 / 注册页
│   ├── profile.html            # 个人主页（含我的标注）
│   ├── course.html             # 课程详情（评分 + 点评 + 知识标注）
│   ├── graph.html              # 知识图谱可视化（力导向图 + 搜索 + 子图）
│   ├── analytics.html          # 分析展示页（关联最多知识点、关联最广的课程、分类分布）
│   ├── rag.html                 # AI 问答页（Graph RAG：知识图谱 + DeepSeek）
│   ├── css/style.css           # 全局样式
│   └── js/api.js               # API 工具函数
└── README.md
```

## 二、运行步骤

### 环境要求

- Python 3.9+
- MySQL 8.0+
- Neo4j 5.x（Community 版即可）
- 浏览器（Chrome / Edge / Safari）

### 1. MySQL 初始化

```bash
mysql -u root -p < mysql/schema.sql
```

这会创建 `course_kg` 数据库，包含 users、ratings、reviews、annotations 四张表，并插入 3 个虚拟用户及初始评分、点评、标注数据。

### 2. Neo4j 初始化

打开 Neo4j Browser（`http://localhost:7474`），把 `neo4j/init.cypher` 全部内容粘贴执行。或者命令行：

```bash
cypher-shell -u neo4j -p <密码> < neo4j/init.cypher
```

脚本会创建全部 67 个节点和约 120 条关系并建立索引。执行后在 Browser 中运行验证：

```
MATCH (n) RETURN labels(n) AS 类型, count(n) AS 数量
```

预期结果：Course=6, KnowledgePoint=45, Culture=4, Organization=4, Person=4, Technology=4。

### 3. 启动应用

```bash
cd backend
pip install -r requirements.txt
python3 app.py
```

打开浏览器访问 `http://127.0.0.1:5000`。

Flask 同时托管前端页面和后端 API，无需额外启动前端服务器。

### 4. 配置

编辑 `backend/config.py`，修改 MySQL 和 Neo4j 连接信息（默认 localhost + 常见端口）。也可通过环境变量覆盖：

```bash
export MYSQL_PASSWORD="你的密码"
export NEO4J_PASSWORD="你的密码"
```

### 5. 测试账号

| 用户名 | 密码 | 昵称 |
|--------|------|------|
| alice | 123456 | 信息管理小A |
| bob | 123456 | 数据科学Bob |
| charlie | 123456 | 图情小C |

## 三、数据说明

| 数据 | 来源 |
|------|------|
| 课程信息 | 信息管理学院教学大纲 |
| 知识点 | 参考《汉语主题词表》体系，结合课程实际内容；部分现代术语（SQL、ERP 等）采用领域通用术语 |
| 中图法分类号 | 《中国图书馆分类法》第五版 |
| 四分类维度 | 文化、组织、个人、计算——基于 PII（People-Information-Technology）框架扩展 |

## 四、功能概览

| 页面 | 功能 |
|------|------|
| 主页 | 6 门课程卡片，含学分、中图法分类号 |
| 登录/注册 | 多用户认证，密码 bcrypt 哈希 |
| 课程详情 | 知识点展示、评分（1-5 星）、文字点评、知识点标注（个人可见） |
| 个人主页 | 查看我的全部标注记录 |
| 图谱可视化 | 力导向图全图 + 单课程子图 + 节点搜索高亮，边标注关系名 |
| 分析展示 | 关联最多的知识点 Top 10、关联最广的课程、分类维度课程分布 |
| AI 问答 | Graph RAG 智能问答 —— 检索知识图谱子图 + DeepSeek LLM 生成答案 |

## 五、技术栈

| 层 | 技术 |
|----|------|
| 图数据库 | Neo4j 5.x |
| 关系数据库 | MySQL 8.0 |
| 后端 | Flask + Flask-Login + PyMySQL + neo4j-python-driver + OpenAI SDK |
| 前端 | HTML/CSS/JS + ECharts 5.4 |
| AI | Graph RAG（知识图谱子图检索 + DeepSeek LLM 生成答案） |
| 本体 | OWL 2（Turtle 格式，Protégé 可编辑） |

### AI 问答配置（Graph RAG）

1. 注册 [DeepSeek](https://platform.deepseek.com) 获取 API Key
2. 在项目根目录创建 `.env` 文件（参考 `.env.example`）：
   ```
   DEEPSEEK_API_KEY=sk-xxxxxxxxxxxxxxxx
   ```
3. `.env` 已在 `.gitignore` 中，不会被提交到 Git
