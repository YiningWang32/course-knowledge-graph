"""课程知识图谱社区系统 — Flask 后端"""

import bcrypt
import pymysql
import os
from openai import OpenAI
from flask import Flask, request, jsonify, send_from_directory
from flask_login import (
    LoginManager, login_user, logout_user,
    login_required, current_user, UserMixin
)
from config import Config
from neo4j_connector import Neo4jConnector

# ============================================================
# 初始化
# ============================================================
FRONTEND_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'frontend')
app = Flask(__name__, static_folder=FRONTEND_DIR, static_url_path='')
app.config.from_object(Config)

login_manager = LoginManager()
login_manager.init_app(app)

# Neo4j
neo4j = Neo4jConnector(
    app.config['NEO4J_URI'],
    app.config['NEO4J_USER'],
    app.config['NEO4J_PASSWORD']
)

# MySQL 连接工具
def get_db():
    return pymysql.connect(
        host=app.config['MYSQL_HOST'],
        port=app.config['MYSQL_PORT'],
        user=app.config['MYSQL_USER'],
        password=app.config['MYSQL_PASSWORD'],
        database=app.config['MYSQL_DB'],
        charset='utf8mb4',
        cursorclass=pymysql.cursors.DictCursor
    )

# ============================================================
# 用户模型
# ============================================================
class User(UserMixin):
    def __init__(self, user_id, username, nickname):
        self.id = user_id
        self.username = username
        self.nickname = nickname


@login_manager.user_loader
def load_user(user_id):
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("SELECT id, username, nickname FROM users WHERE id = %s", (user_id,))
            row = cur.fetchone()
            if row:
                return User(row['id'], row['username'], row['nickname'])
    finally:
        db.close()
    return None

# ============================================================
# 认证 API
# ============================================================

@app.route('/api/register', methods=['POST'])
def register():
    data = request.json
    username = data.get('username', '').strip()
    password = data.get('password', '')
    nickname = data.get('nickname', username)

    if not username or not password:
        return jsonify({"error": "用户名和密码不能为空"}), 400
    if len(password) < 6:
        return jsonify({"error": "密码至少6位"}), 400

    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("SELECT id FROM users WHERE username = %s", (username,))
            if cur.fetchone():
                return jsonify({"error": "用户名已存在"}), 409

            hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
            cur.execute(
                "INSERT INTO users (username, password, nickname) VALUES (%s, %s, %s)",
                (username, hashed.decode('utf-8'), nickname)
            )
            db.commit()
            user_id = cur.lastrowid
    finally:
        db.close()

    user = User(user_id, username, nickname)
    login_user(user)
    return jsonify({"message": "注册成功", "user": {"id": user_id, "username": username, "nickname": nickname}})


@app.route('/api/login', methods=['POST'])
def login():
    data = request.json
    username = data.get('username', '').strip()
    password = data.get('password', '')

    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("SELECT id, username, password, nickname FROM users WHERE username = %s", (username,))
            row = cur.fetchone()
    finally:
        db.close()

    if not row:
        return jsonify({"error": "用户名不存在"}), 401

    if bcrypt.checkpw(password.encode('utf-8'), row['password'].encode('utf-8')):
        user = User(row['id'], row['username'], row['nickname'])
        login_user(user)
        return jsonify({
            "message": "登录成功",
            "user": {"id": user.id, "username": user.username, "nickname": user.nickname}
        })

    return jsonify({"error": "密码错误"}), 401


@app.route('/api/logout', methods=['POST'])
@login_required
def logout():
    logout_user()
    return jsonify({"message": "已注销"})


@app.route('/api/me', methods=['GET'])
def me():
    if current_user.is_authenticated:
        return jsonify({
            "authenticated": True,
            "user": {"id": current_user.id, "username": current_user.username, "nickname": current_user.nickname}
        })
    return jsonify({"authenticated": False})

# ============================================================
# 课程 API
# ============================================================

@app.route('/api/courses', methods=['GET'])
def get_courses():
    courses = neo4j.get_all_courses()
    return jsonify(courses)


@app.route('/api/courses/<int:course_id>', methods=['GET'])
def get_course_detail(course_id):
    detail = neo4j.get_course_detail(course_id)

    if not detail['course']:
        return jsonify({"error": "课程不存在"}), 404

    # 从 MySQL 获取评分和点评
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("SELECT AVG(score) AS avg_score, COUNT(*) AS rating_count FROM ratings WHERE course_id = %s", (course_id,))
            stats = cur.fetchone()

            cur.execute("""
                SELECT r.id, r.content, r.created_at, u.username, u.nickname
                FROM reviews r JOIN users u ON r.user_id = u.id
                WHERE r.course_id = %s ORDER BY r.created_at DESC
            """, (course_id,))
            reviews = cur.fetchall()
    finally:
        db.close()

    detail['avg_score'] = round(float(stats['avg_score']), 1) if stats['avg_score'] else None
    detail['rating_count'] = stats['rating_count']
    detail['reviews'] = reviews
    return jsonify(detail)


# ============================================================
# 评分 API
# ============================================================

@app.route('/api/courses/<int:course_id>/rate', methods=['POST'])
@login_required
def rate_course(course_id):
    data = request.json
    score = data.get('score')
    if not score or score < 1 or score > 5:
        return jsonify({"error": "评分需在1-5之间"}), 400

    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("""
                INSERT INTO ratings (user_id, course_id, score)
                VALUES (%s, %s, %s)
                ON DUPLICATE KEY UPDATE score = VALUES(score)
            """, (current_user.id, course_id, score))
            db.commit()
    finally:
        db.close()
    return jsonify({"message": "评分成功", "score": score})


# ============================================================
# 点评 API
# ============================================================

@app.route('/api/courses/<int:course_id>/review', methods=['POST'])
@login_required
def review_course(course_id):
    data = request.json
    content = data.get('content', '').strip()
    if not content:
        return jsonify({"error": "点评内容不能为空"}), 400

    db = get_db()
    review_id = None
    try:
        with db.cursor() as cur:
            cur.execute(
                "INSERT INTO reviews (user_id, course_id, content) VALUES (%s, %s, %s)",
                (current_user.id, course_id, content)
            )
            db.commit()
            review_id = cur.lastrowid
    finally:
        db.close()
    return jsonify({"message": "点评成功", "review_id": review_id}), 201


# ============================================================
# 标注 API
# ============================================================

@app.route('/api/knowledge-points/<int:kp_id>/annotate', methods=['POST'])
@login_required
def annotate_kp(kp_id):
    data = request.json
    tag = data.get('tag', '').strip()
    note = data.get('note', '').strip()
    if not tag and not note:
        return jsonify({"error": "标签或批注至少填一项"}), 400

    db = get_db()
    annotation_id = None
    try:
        with db.cursor() as cur:
            cur.execute(
                "INSERT INTO annotations (user_id, kp_id, tag, note) VALUES (%s, %s, %s, %s)",
                (current_user.id, kp_id, tag, note)
            )
            db.commit()
            annotation_id = cur.lastrowid
    finally:
        db.close()
    return jsonify({"message": "标注成功", "annotation_id": annotation_id}), 201


@app.route('/api/knowledge-points/<int:kp_id>/annotations', methods=['GET'])
def get_kp_annotations(kp_id):
    """查看当前用户对某知识点的标注（个人可见）"""
    if not current_user.is_authenticated:
        return jsonify([])
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("""
                SELECT a.id, a.tag, a.note, a.created_at, u.username, u.nickname
                FROM annotations a JOIN users u ON a.user_id = u.id
                WHERE a.kp_id = %s AND a.user_id = %s
                ORDER BY a.created_at DESC
            """, (kp_id, current_user.id))
            annotations = cur.fetchall()
    finally:
        db.close()
    return jsonify(annotations)


@app.route('/api/my/annotations', methods=['GET'])
@login_required
def my_annotations():
    """获取当前用户的所有标注"""
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute("""
                SELECT a.id, a.kp_id, a.tag, a.note, a.created_at
                FROM annotations a
                WHERE a.user_id = %s
                ORDER BY a.created_at DESC
            """, (current_user.id,))
            annotations = cur.fetchall()
    finally:
        db.close()
    return jsonify(annotations)

# ============================================================
# 图谱 API
# ============================================================

@app.route('/api/graph/full', methods=['GET'])
def get_full_graph():
    return jsonify(neo4j.get_full_graph())


@app.route('/api/graph/course/<int:course_id>', methods=['GET'])
def get_course_subgraph(course_id):
    return jsonify(neo4j.get_course_subgraph(course_id))

# ============================================================
# 分析 API
# ============================================================

@app.route('/api/analytics/top-kps', methods=['GET'])
def get_top_kps():
    return jsonify(neo4j.get_top_kps_by_degree(limit=10))


@app.route('/api/analytics/shared-kps', methods=['GET'])
def get_shared_kps():
    return jsonify(neo4j.get_courses_shared_kps())


@app.route('/api/analytics/center-courses', methods=['GET'])
def get_center_courses():
    return jsonify(neo4j.get_center_courses())


@app.route('/api/analytics/category-coverage', methods=['GET'])
def get_category_coverage():
    return jsonify(neo4j.get_category_coverage())


@app.route('/api/analytics/summary', methods=['GET'])
def get_summary():
    """综合分析摘要"""
    top_kps = neo4j.get_top_kps_by_degree(5)
    center_courses = neo4j.get_center_courses()
    shared = neo4j.get_courses_shared_kps()
    return jsonify({
        "top_kps": top_kps,
        "center_courses": center_courses,
        "shared_kps": shared[:10]
    })

# ============================================================
# Graph RAG 问答 API
# ============================================================

# DeepSeek 客户端（懒初始化）
_llm_client = None

def get_llm_client():
    global _llm_client
    if _llm_client is None:
        api_key = app.config.get('DEEPSEEK_API_KEY', '')
        if not api_key:
            raise ValueError("未配置 DEEPSEEK_API_KEY，无法调用 LLM")
        _llm_client = OpenAI(
            api_key=api_key,
            base_url=app.config.get('DEEPSEEK_BASE_URL', 'https://api.deepseek.com')
        )
    return _llm_client


@app.route('/api/rag/ask', methods=['POST'])
def rag_ask():
    """Graph RAG 问答：检索知识图谱上下文 → LLM 生成答案"""
    data = request.json
    question = data.get('question', '').strip()
    if not question:
        return jsonify({"error": "问题不能为空"}), 400

    # Step 1: 从 Neo4j 检索相关子图
    retrieval = neo4j.search_relevant_context(question)
    context_text = retrieval['context_text']

    # Step 2: 拼接 prompt
    system_prompt = """你是课程知识图谱的智能助手。你会收到从知识图谱中检索到的上下文信息，
请基于这些信息回答用户的问题。

要求：
1. 仅依据提供的图谱上下文作答，不要编造不存在的信息
2. 如果上下文不足以回答问题，请诚实说明
3. 答案用中文，简洁清晰，层次分明
4. 可以在答案末尾给出学习建议或相关课程推荐"""

    user_prompt = f"""知识图谱上下文：
{context_text}

用户问题：{question}

请基于以上知识图谱上下文回答。"""

    # Step 3: 调用 LLM
    try:
        client = get_llm_client()
        resp = client.chat.completions.create(
            model=app.config.get('DEEPSEEK_MODEL', 'deepseek-chat'),
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            temperature=0.3,
            max_tokens=1500
        )
        answer = resp.choices[0].message.content
    except Exception as e:
        return jsonify({"error": f"LLM 调用失败: {str(e)}"}), 500

    return jsonify({
        "question": question,
        "answer": answer,
        "sources": {
            "matched_nodes": retrieval['matched_nodes'],
            "relationships": retrieval['relationships']
        }
    })


# ============================================================
# 前端页面路由
# ============================================================
@app.route('/')
def index():
    return send_from_directory(FRONTEND_DIR, 'index.html')

@app.route('/<path:filename>')
def serve_static(filename):
    if os.path.exists(os.path.join(FRONTEND_DIR, filename)):
        return send_from_directory(FRONTEND_DIR, filename)
    return jsonify({"error": "Not found"}), 404

# ============================================================
# 启动
# ============================================================
if __name__ == '__main__':
    app.run(debug=True, port=5001)
