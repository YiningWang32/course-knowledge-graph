"""Neo4j 数据库连接与查询工具"""

from neo4j import GraphDatabase


class Neo4jConnector:
    def __init__(self, uri, user, password):
        self._driver = GraphDatabase.driver(uri, auth=(user, password))

    def close(self):
        self._driver.close()

    def query(self, cypher, params=None):
        """执行查询并返回记录列表"""
        with self._driver.session() as session:
            result = session.run(cypher, params or {})
            return [record.data() for record in result]

    # ---------- 课程相关 ----------

    def get_all_courses(self):
        """获取所有课程"""
        return self.query("""
            MATCH (c:Course)
            RETURN c.id AS id, c.name AS name, c.clc AS clc, c.credit AS credit
            ORDER BY c.id
        """)

    def get_course_detail(self, course_id):
        """获取课程详情及其知识点"""
        course = self.query("""
            MATCH (c:Course {id: $id})
            RETURN c.id AS id, c.name AS name, c.clc AS clc, c.credit AS credit
        """, {"id": course_id})

        kps = self.query("""
            MATCH (c:Course {id: $id})-[:HAS_KNOWLEDGE_POINT]->(kp:KnowledgePoint)
            RETURN kp.id AS id, kp.name AS name
            ORDER BY kp.id
        """, {"id": course_id})

        categories = self.query("""
            MATCH (c:Course {id: $id})-[:BELONGS_TO]->(cat)
            RETURN labels(cat) AS category_type, cat.name AS name
        """, {"id": course_id})

        return {
            "course": course[0] if course else None,
            "knowledge_points": kps,
            "categories": categories
        }

    def get_shared_kps(self, course_id1, course_id2):
        """获取两门课程共享的知识点（同名）"""
        return self.query("""
            MATCH (c1:Course {id: $id1})-[:HAS_KNOWLEDGE_POINT]->(kp:KnowledgePoint)
            MATCH (c2:Course {id: $id2})-[:HAS_KNOWLEDGE_POINT]->(kp)
            RETURN kp.id AS id, kp.name AS name
        """, {"id1": course_id1, "id2": course_id2})

    # ---------- 图谱可视化 ----------

    def get_full_graph(self):
        """获取完整图谱数据（所有节点和关系）"""
        nodes = self.query("""
            MATCH (n)
            RETURN n.id AS id, n.name AS name, labels(n) AS labels
        """)

        edges = self.query("""
            MATCH (a)-[r]->(b)
            RETURN a.id AS source, b.id AS target, type(r) AS relationship
        """)

        return {"nodes": nodes, "edges": edges}

    def get_course_subgraph(self, course_id):
        """获取某课程相关的子图（从全图数据中按需截取，避免复杂 Cypher）"""
        full = self.get_full_graph()
        all_nodes, all_edges = full['nodes'], full['edges']

        # 建立节点索引: id → node
        node_by_id = {}
        for n in all_nodes:
            nid = n['id']
            if nid not in node_by_id:
                node_by_id[nid] = n

        # 找到与 course 直接关联的节点
        related_ids = {course_id}
        for e in all_edges:
            src, tgt, rel = e['source'], e['target'], e['relationship']
            if src == course_id and rel in ('HAS_KNOWLEDGE_POINT', 'BELONGS_TO'):
                related_ids.add(tgt)
            elif tgt == course_id and rel == 'HAS_KNOWLEDGE_POINT':
                related_ids.add(src)

        # 筛选节点
        nodes = [node_by_id[nid] for nid in related_ids if nid in node_by_id]

        # 筛选边（两端都在节点集中）
        edges = [e for e in all_edges
                 if e['source'] in related_ids and e['target'] in related_ids]

        return {"nodes": nodes, "edges": edges}

    # ---------- 分析查询 ----------

    def get_top_kps_by_degree(self, limit=10):
        """度数最高的知识点（被关联最多的知识点）"""
        return self.query("""
            MATCH (kp:KnowledgePoint)-[r]-()
            RETURN kp.id AS id, kp.name AS name, count(r) AS degree
            ORDER BY degree DESC
            LIMIT $limit
        """, {"limit": limit})

    def get_courses_shared_kps(self):
        """课程之间共享知识点数量"""
        return self.query("""
            MATCH (c1:Course)-[:HAS_KNOWLEDGE_POINT]->(kp:KnowledgePoint)
                   <-[:HAS_KNOWLEDGE_POINT]-(c2:Course)
            WHERE id(c1) < id(c2)
            RETURN c1.name AS course1, c2.name AS course2,
                   count(kp) AS shared_count
            ORDER BY shared_count DESC
        """)

    def get_center_courses(self):
        """度数中心性最高的课程"""
        return self.query("""
            MATCH (c:Course)-[r]-()
            RETURN c.id AS id, c.name AS name, count(r) AS degree
            ORDER BY degree DESC
        """)

    # ---------- Graph RAG 检索 ----------

    def search_relevant_context(self, question):
        """根据用户问题检索知识图谱中相关的上下文子图。
        策略：将问题与节点名称模糊匹配，再展开邻居关系，返回结构化上下文。
        """
        # 第一步：在 KnowledgePoint、Course、Category 节点中，按名称子串匹配
        matched = self.query("""
            MATCH (n)
            WHERE (n:KnowledgePoint OR n:Course
                   OR n:Culture OR n:Organization OR n:Person OR n:Technology)
            RETURN n.id AS id, n.name AS name, labels(n) AS labels
        """)

        # 简单的子串匹配（中文分词更适合用 LLM，这里务实处理）
        matched_nodes = []
        question_lower = question.lower()
        for node in matched:
            name = node.get('name', '')
            if name and (name in question or any(
                len(kw) >= 2 and kw in name
                for kw in question.replace('？', '').replace('?', '')
                          .replace('，', ' ').replace('、', ' ')
                          .replace('的', ' ').replace('了', ' ')
                          .split()
            )):
                matched_nodes.append(node)

        # 如果没有精确匹配，放宽到单字匹配
        if not matched_nodes:
            for node in matched:
                name = node.get('name', '')
                if name and any(ch in name for ch in question if ch.isalpha() or '一' <= ch <= '鿿'):
                    matched_nodes.append(node)

        if not matched_nodes:
            return {
                "matched_nodes": [],
                "relationships": [],
                "context_text": "知识图谱中未找到与问题直接相关的内容。请尝试更具体的问题。"
            }

        # 限制匹配数量
        matched_nodes = matched_nodes[:8]
        matched_ids = [n['id'] for n in matched_nodes]

        # 第二步：获取这些节点的一跳邻居关系（同时包括直接关系和邻居节点）
        # 先查询匹配节点之间的直接关系
        direct_rels = self.query("""
            MATCH (a)-[r]->(b)
            WHERE a.id IN $ids AND b.id IN $ids
            RETURN a.id AS source, a.name AS source_name,
                   b.id AS target, b.name AS target_name,
                   type(r) AS relationship,
                   labels(a) AS source_labels, labels(b) AS target_labels
        """, {"ids": matched_ids})

        # 再查询匹配节点的一跳邻居（即使邻居不在匹配列表中）
        neighbor_rels = self.query("""
            MATCH (a)-[r]->(b)
            WHERE a.id IN $ids AND NOT b.id IN $ids
            RETURN a.id AS source, a.name AS source_name,
                   b.id AS target, b.name AS target_name,
                   type(r) AS relationship,
                   labels(a) AS source_labels, labels(b) AS target_labels
            UNION
            MATCH (a)-[r]->(b)
            WHERE NOT a.id IN $ids AND b.id IN $ids
            RETURN a.id AS source, a.name AS source_name,
                   b.id AS target, b.name AS target_name,
                   type(r) AS relationship,
                   labels(a) AS source_labels, labels(b) AS target_labels
        """, {"ids": matched_ids})

        relationships = direct_rels + neighbor_rels

        # 收集所有涉及的邻居节点（不在原匹配列表中）
        neighbor_ids = set()
        for r in neighbor_rels:
            if r['source'] not in [n['id'] for n in matched_nodes]:
                neighbor_ids.add(r['source'])
                matched_nodes.append({
                    'id': r['source'], 'name': r['source_name'],
                    'labels': r['source_labels']
                })
            if r['target'] not in [n['id'] for n in matched_nodes]:
                neighbor_ids.add(r['target'])
                matched_nodes.append({
                    'id': r['target'], 'name': r['target_name'],
                    'labels': r['target_labels']
                })

        # 第三步：构造结构化的上下文文本
        node_info = {}
        for n in matched_nodes:
            labels = n['labels']
            type_name = '知识点' if 'KnowledgePoint' in labels else \
                        '课程' if 'Course' in labels else '分类维度'
            node_info[n['id']] = f"[{type_name}] {n['name']}"

        context_parts = []
        context_parts.append("【知识图谱中的相关节点】")
        for nid, info in node_info.items():
            context_parts.append(f"  • {info}")

        if relationships:
            context_parts.append("\n【节点之间的关系】")
            for r in relationships:
                s_name = r['source_name']
                t_name = r['target_name']
                rel = r['relationship']
                rel_cn = {
                    'HAS_KNOWLEDGE_POINT': '包含知识点',
                    'BELONGS_TO': '属于分类',
                }.get(rel, rel)
                context_parts.append(f"  • {s_name} --[{rel_cn}]--> {t_name}")

        return {
            "matched_nodes": [{"id": n['id'], "name": n['name'], "labels": n['labels']}
                              for n in matched_nodes],
            "relationships": relationships,
            "context_text": "\n".join(context_parts)
        }

    def get_category_coverage(self):
        """每个分类维度下有多少课程"""
        return self.query("""
            MATCH (c:Course)-[:BELONGS_TO]->(cat)
            RETURN labels(cat)[0] AS category_type, cat.name AS name,
                   count(c) AS course_count
            ORDER BY category_type, cat.name
        """)
