// ============================================================
// 课程知识图谱系统 — Neo4j 图数据库初始化脚本
// 使用方式：在 Neo4j Browser 中逐段执行，或
//          cypher-shell -u neo4j -p password < init.cypher
// ============================================================

// ---------- 清空数据库（首次执行可忽略警告） ----------
MATCH (n) DETACH DELETE n;

// ============================================================
// 第一部分：创建节点
// ============================================================

// -------- 课程节点 (Course) --------
CREATE (:Course {id: 1,  name: '信息组织',             clc: 'G254',      credit: 3});
CREATE (:Course {id: 2,  name: '数据思维',             clc: 'TP274',     credit: 2});
CREATE (:Course {id: 3,  name: '信息检索',             clc: 'G254.9',    credit: 3});
CREATE (:Course {id: 4,  name: '信息资源管理导论',      clc: 'G203',      credit: 2});
CREATE (:Course {id: 40, name: '数据库原理与应用',      clc: 'TP311.13',  credit: 3});
CREATE (:Course {id: 46, name: '管理信息系统',          clc: 'C931.6',    credit: 3});

// -------- 知识点节点 (KnowledgePoint) — 信息组织 --------
CREATE (:KnowledgePoint {id: 5,  name: '信息标引'});
CREATE (:KnowledgePoint {id: 6,  name: '分类法'});
CREATE (:KnowledgePoint {id: 7,  name: '主题法'});
CREATE (:KnowledgePoint {id: 8,  name: '元数据'});
CREATE (:KnowledgePoint {id: 9,  name: '信息描述'});
CREATE (:KnowledgePoint {id: 10, name: '受控词表'});
CREATE (:KnowledgePoint {id: 11, name: '本体构建'});
CREATE (:KnowledgePoint {id: 12, name: '知识组织'});
CREATE (:KnowledgePoint {id: 13, name: '知识图谱'});

// -------- 知识点节点 — 数据思维 --------
CREATE (:KnowledgePoint {id: 14, name: '数据采集'});
CREATE (:KnowledgePoint {id: 15, name: '数据清洗'});
CREATE (:KnowledgePoint {id: 16, name: '数据分析'});
CREATE (:KnowledgePoint {id: 17, name: '数据可视化'});
CREATE (:KnowledgePoint {id: 18, name: '数据建模'});
CREATE (:KnowledgePoint {id: 19, name: '结构化数据'});
CREATE (:KnowledgePoint {id: 20, name: '非结构化数据'});
CREATE (:KnowledgePoint {id: 21, name: '统计思维'});
CREATE (:KnowledgePoint {id: 22, name: '数据治理'});

// -------- 知识点节点 — 信息检索 --------
CREATE (:KnowledgePoint {id: 23, name: '检索语言'});
CREATE (:KnowledgePoint {id: 24, name: '检索策略'});
CREATE (:KnowledgePoint {id: 25, name: '布尔检索'});
CREATE (:KnowledgePoint {id: 26, name: '倒排索引'});
CREATE (:KnowledgePoint {id: 27, name: '全文检索'});
CREATE (:KnowledgePoint {id: 28, name: '检索评价'});
CREATE (:KnowledgePoint {id: 29, name: 'TF-IDF'});
CREATE (:KnowledgePoint {id: 30, name: '向量空间模型'});

// -------- 知识点节点 — 信息资源管理导论 --------
CREATE (:KnowledgePoint {id: 31, name: '信息资源'});
CREATE (:KnowledgePoint {id: 32, name: '信息管理'});
CREATE (:KnowledgePoint {id: 33, name: '信息系统'});
CREATE (:KnowledgePoint {id: 34, name: '知识管理'});
CREATE (:KnowledgePoint {id: 35, name: '信息安全'});
CREATE (:KnowledgePoint {id: 36, name: '信息伦理'});
CREATE (:KnowledgePoint {id: 37, name: '用户画像'});
CREATE (:KnowledgePoint {id: 38, name: '信息采集'});
CREATE (:KnowledgePoint {id: 39, name: '信息分析'});

// -------- 知识点节点 — 数据库原理与应用 --------
CREATE (:KnowledgePoint {id: 41, name: '数据库'});
CREATE (:KnowledgePoint {id: 42, name: '关系数据库'});
CREATE (:KnowledgePoint {id: 43, name: 'SQL'});
CREATE (:KnowledgePoint {id: 44, name: 'ER模型'});
CREATE (:KnowledgePoint {id: 45, name: '数据库设计'});

// -------- 知识点节点 — 管理信息系统 --------
CREATE (:KnowledgePoint {id: 47, name: '管理信息系统'});
CREATE (:KnowledgePoint {id: 48, name: 'ERP'});
CREATE (:KnowledgePoint {id: 49, name: '业务流程'});
CREATE (:KnowledgePoint {id: 50, name: '决策支持系统'});
CREATE (:KnowledgePoint {id: 51, name: '系统分析'});

// -------- 文化类别 (Culture) --------
CREATE (:Culture {id: 52, name: '知识传播'});
CREATE (:Culture {id: 53, name: '知识组织'});
CREATE (:Culture {id: 54, name: '信息素养'});
CREATE (:Culture {id: 55, name: '数字文化'});

// -------- 组织类别 (Organization) --------
CREATE (:Organization {id: 56, name: '图书馆'});
CREATE (:Organization {id: 57, name: '档案馆'});
CREATE (:Organization {id: 58, name: '企业'});
CREATE (:Organization {id: 59, name: '政府机构'});

// -------- 个人类别 (Person) --------
CREATE (:Person {id: 60, name: '学生'});
CREATE (:Person {id: 61, name: '研究人员'});
CREATE (:Person {id: 62, name: '信息管理人员'});
CREATE (:Person {id: 63, name: '决策者'});

// -------- 计算类别 (Technology) --------
CREATE (:Technology {id: 64, name: '知识图谱'});
CREATE (:Technology {id: 65, name: '信息检索技术'});
CREATE (:Technology {id: 66, name: '数据库技术'});
CREATE (:Technology {id: 67, name: '数据分析'});

// ============================================================
// 第二部分：创建关系
// ============================================================

// -------- HAS_KNOWLEDGE_POINT: 课程 → 知识点 --------

// 信息组织 (9)
MATCH (c:Course {id: 1}), (kp:KnowledgePoint) WHERE kp.id IN [5,6,7,8,9,10,11,12,13]
CREATE (c)-[:HAS_KNOWLEDGE_POINT]->(kp);

// 数据思维 (9)
MATCH (c:Course {id: 2}), (kp:KnowledgePoint) WHERE kp.id IN [14,15,16,17,18,19,20,21,22]
CREATE (c)-[:HAS_KNOWLEDGE_POINT]->(kp);

// 信息检索 (8)
MATCH (c:Course {id: 3}), (kp:KnowledgePoint) WHERE kp.id IN [23,24,25,26,27,28,29,30]
CREATE (c)-[:HAS_KNOWLEDGE_POINT]->(kp);

// 信息资源管理导论 (9)
MATCH (c:Course {id: 4}), (kp:KnowledgePoint) WHERE kp.id IN [31,32,33,34,35,36,37,38,39]
CREATE (c)-[:HAS_KNOWLEDGE_POINT]->(kp);

// 数据库原理与应用 (5)
MATCH (c:Course {id: 40}), (kp:KnowledgePoint) WHERE kp.id IN [41,42,43,44,45]
CREATE (c)-[:HAS_KNOWLEDGE_POINT]->(kp);

// 管理信息系统 (5)
MATCH (c:Course {id: 46}), (kp:KnowledgePoint) WHERE kp.id IN [47,48,49,50,51]
CREATE (c)-[:HAS_KNOWLEDGE_POINT]->(kp);

// -------- BELONGS_TO: 课程 → 四分类 --------

// 信息组织
MATCH (c:Course {id: 1})
MATCH (cul:Culture {id: 53}), (org:Organization {id: 56}),
      (per:Person {id: 60}), (tec:Technology {id: 64})
CREATE (c)-[:BELONGS_TO]->(cul),
       (c)-[:BELONGS_TO]->(org),
       (c)-[:BELONGS_TO]->(per),
       (c)-[:BELONGS_TO]->(tec);

// 数据思维
MATCH (c:Course {id: 2})
MATCH (cul:Culture {id: 55}), (org:Organization {id: 58}),
      (per:Person {id: 63}), (tec:Technology {id: 67})
CREATE (c)-[:BELONGS_TO]->(cul),
       (c)-[:BELONGS_TO]->(org),
       (c)-[:BELONGS_TO]->(per),
       (c)-[:BELONGS_TO]->(tec);

// 信息检索
MATCH (c:Course {id: 3})
MATCH (cul:Culture {id: 54}), (org:Organization {id: 56}),
      (per:Person {id: 61}), (tec:Technology {id: 65})
CREATE (c)-[:BELONGS_TO]->(cul),
       (c)-[:BELONGS_TO]->(org),
       (c)-[:BELONGS_TO]->(per),
       (c)-[:BELONGS_TO]->(tec);

// 信息资源管理导论
MATCH (c:Course {id: 4})
MATCH (cul:Culture {id: 52}), (org:Organization {id: 58}),
      (per:Person {id: 62}), (tec:Technology {id: 67})
CREATE (c)-[:BELONGS_TO]->(cul),
       (c)-[:BELONGS_TO]->(org),
       (c)-[:BELONGS_TO]->(per),
       (c)-[:BELONGS_TO]->(tec);

// 数据库原理与应用
MATCH (c:Course {id: 40})
MATCH (cul:Culture {id: 55}), (org:Organization {id: 58}),
      (per:Person {id: 62}), (tec:Technology {id: 66})
CREATE (c)-[:BELONGS_TO]->(cul),
       (c)-[:BELONGS_TO]->(org),
       (c)-[:BELONGS_TO]->(per),
       (c)-[:BELONGS_TO]->(tec);

// 管理信息系统
MATCH (c:Course {id: 46})
MATCH (cul:Culture {id: 54}), (org:Organization {id: 58}),
      (per:Person {id: 63}), (tec:Technology {id: 66})
CREATE (c)-[:BELONGS_TO]->(cul),
       (c)-[:BELONGS_TO]->(org),
       (c)-[:BELONGS_TO]->(per),
       (c)-[:BELONGS_TO]->(tec);

// -------- STRONG_RELATED: 课程 ↔ 课程 --------
MATCH (a:Course {id: 1}), (b:Course {id: 3}) CREATE (a)-[:STRONG_RELATED]->(b);
MATCH (a:Course {id: 1}), (b:Course {id: 4}) CREATE (a)-[:STRONG_RELATED]->(b);
MATCH (a:Course {id: 2}), (b:Course {id: 4}) CREATE (a)-[:STRONG_RELATED]->(b);
MATCH (a:Course {id: 3}), (b:Course {id: 4}) CREATE (a)-[:STRONG_RELATED]->(b);

// -------- WEAK_RELATED: 课程 ↔ 课程 --------
MATCH (a:Course {id: 1}), (b:Course {id: 2}) CREATE (a)-[:WEAK_RELATED]->(b);
MATCH (a:Course {id: 2}), (b:Course {id: 3}) CREATE (a)-[:WEAK_RELATED]->(b);

// -------- BROADER_THAN: 知识点间上下位关系 --------
MATCH (a {id: 5}),  (b {id: 9})  CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 8}),  (b {id: 9})  CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 11}), (b {id: 12}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 11}), (b {id: 13}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 12}), (b {id: 13}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 16}), (b {id: 39}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 23}), (b {id: 24}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 24}), (b {id: 25}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 25}), (b {id: 27}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 26}), (b {id: 27}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 29}), (b {id: 30}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 31}), (b {id: 32}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a {id: 32}), (b {id: 34}) CREATE (a)-[:BROADER_THAN]->(b);

// -------- SYNONYMOUS_WITH: 知识点间同义关系 --------
MATCH (a {id: 6}),  (b {id: 7})  CREATE (a)-[:SYNONYMOUS_WITH]->(b);
MATCH (a {id: 10}), (b {id: 23}) CREATE (a)-[:SYNONYMOUS_WITH]->(b);
MATCH (a {id: 14}), (b {id: 38}) CREATE (a)-[:SYNONYMOUS_WITH]->(b);
MATCH (a {id: 16}), (b {id: 39}) CREATE (a)-[:SYNONYMOUS_WITH]->(b);

// -------- RELATED: 知识点间相关关系 --------
MATCH (a {id: 5}),  (b {id: 10}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 6}),  (b {id: 23}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 7}),  (b {id: 23}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 8}),  (b {id: 31}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 9}),  (b {id: 31}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 11}), (b {id: 34}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 12}), (b {id: 34}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 13}), (b {id: 34}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 14}), (b {id: 20}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 15}), (b {id: 20}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 16}), (b {id: 28}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 16}), (b {id: 17}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 16}), (b {id: 21}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 17}), (b {id: 39}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 18}), (b {id: 26}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 18}), (b {id: 30}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 19}), (b {id: 20}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 22}), (b {id: 33}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 23}), (b {id: 10}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 31}), (b {id: 35}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 31}), (b {id: 36}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 33}), (b {id: 22}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 34}), (b {id: 11}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 34}), (b {id: 13}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 35}), (b {id: 36}) CREATE (a)-[:RELATED]->(b);
MATCH (a {id: 37}), (b {id: 16}) CREATE (a)-[:RELATED]->(b);

// -------- 新课知识点语义连接（防止孤立） --------
MATCH (a:KnowledgePoint {id: 41}), (b:KnowledgePoint {id: 18}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 43}), (b:KnowledgePoint {id: 16}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 44}), (b:KnowledgePoint {id: 18}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 42}), (b:KnowledgePoint {id: 43}) CREATE (a)-[:BROADER_THAN]->(b);
MATCH (a:KnowledgePoint {id: 45}), (b:KnowledgePoint {id: 33}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 47}), (b:KnowledgePoint {id: 33}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 48}), (b:KnowledgePoint {id: 33}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 50}), (b:KnowledgePoint {id: 16}) CREATE (a)-[:RELATED]->(b);
MATCH (a:KnowledgePoint {id: 51}), (b:KnowledgePoint {id: 33}) CREATE (a)-[:RELATED]->(b);

// -------- 补充组织维度连接（档案馆、政府机构） --------
MATCH (c:Course {id: 3}), (org:Organization {id: 57}) CREATE (c)-[:BELONGS_TO]->(org);
MATCH (c:Course {id: 4}), (org:Organization {id: 59}) CREATE (c)-[:BELONGS_TO]->(org);

// ============================================================
// 第三部分：创建索引（加速查询）
// ============================================================
CREATE INDEX idx_course_id  IF NOT EXISTS FOR (c:Course)         ON (c.id);
CREATE INDEX idx_kp_id      IF NOT EXISTS FOR (kp:KnowledgePoint) ON (kp.id);
CREATE INDEX idx_culture_id IF NOT EXISTS FOR (c:Culture)        ON (c.id);
CREATE INDEX idx_org_id     IF NOT EXISTS FOR (o:Organization)   ON (o.id);
CREATE INDEX idx_person_id  IF NOT EXISTS FOR (p:Person)         ON (p.id);
CREATE INDEX idx_tech_id    IF NOT EXISTS FOR (t:Technology)     ON (t.id);

// ============================================================
// 验证查询（可单独执行以确认初始化成功）
// ============================================================
// MATCH (n) RETURN labels(n) AS 类型, count(n) AS 数量;
// 预期: Course=6, KnowledgePoint=45, Culture=4, Organization=4, Person=4, Technology=4
//
// MATCH ()-[r]->() RETURN type(r) AS 关系类型, count(r) AS 数量 ORDER BY 数量 DESC;
