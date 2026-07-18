-- ============================================================
-- 课程知识图谱社区系统 — MySQL 数据库初始化脚本
-- 使用方式：mysql -u root -p < schema.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS course_kg DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE course_kg;

-- ============================================================
-- 用户表
-- ============================================================
DROP TABLE IF EXISTS annotations;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,          -- 存储 bcrypt 哈希
    nickname    VARCHAR(50),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- 课程评分表（1-5星）
-- ============================================================
CREATE TABLE ratings (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    course_id   INT NOT NULL,                   -- 对应 Neo4j 中 Course 节点的 id
    score       TINYINT NOT NULL CHECK (score BETWEEN 1 AND 5),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_rating (user_id, course_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 课程点评表
-- ============================================================
CREATE TABLE reviews (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    course_id   INT NOT NULL,                   -- 对应 Neo4j 中 Course 节点的 id
    content     TEXT NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 知识点标注表
-- ============================================================
CREATE TABLE annotations (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    kp_id       INT NOT NULL,                   -- 对应 Neo4j 中 KnowledgePoint 节点的 id
    tag         VARCHAR(100),                   -- 自定义标签
    note        TEXT,                           -- 个人批注内容
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 初始数据：3 个虚拟用户
-- 密码均为 "123456" 的 bcrypt 哈希
-- ============================================================
INSERT INTO users (username, password, nickname) VALUES
('alice',   '$2b$12$LJ3m4ys3GZfnYMz8kVsKaOGqjZP0JqV0n6PxR3vK8mN2fH7sT9uWq', '信息管理小A'),
('bob',     '$2b$12$LJ3m4ys3GZfnYMz8kVsKaOGqjZP0JqV0n6PxR3vK8mN2fH7sT9uWq', '数据科学Bob'),
('charlie', '$2b$12$LJ3m4ys3GZfnYMz8kVsKaOGqjZP0JqV0n6PxR3vK8mN2fH7sT9uWq', '图情小C');

-- ============================================================
-- 初始数据：课程评分（每个用户评价 3 门课）
-- course_id 对应：1=信息组织 2=数据思维 3=信息检索
--                  4=信息资源管理导论 40=数据库原理与应用 46=管理信息系统
-- ============================================================
INSERT INTO ratings (user_id, course_id, score) VALUES
-- alice (id=1)
(1, 1, 5),   -- 信息组织 5星
(1, 3, 4),   -- 信息检索 4星
(1, 4, 4),   -- 信息资源管理导论 4星
-- bob (id=2)
(2, 2, 5),   -- 数据思维 5星
(2, 40, 5),  -- 数据库原理与应用 5星
(2, 46, 4),  -- 管理信息系统 4星
-- charlie (id=3)
(3, 1, 4),   -- 信息组织 4星
(3, 2, 4),   -- 数据思维 4星
(3, 46, 5);  -- 管理信息系统 5星

-- ============================================================
-- 初始数据：课程点评
-- ============================================================
INSERT INTO reviews (user_id, course_id, content) VALUES
(1, 1, '信息组织课让我真正理解了分类法和主题法的区别，非常实用！'),
(1, 3, '检索评价那部分对写论文很有帮助，学会用查准率和查全率评估检索效果。'),
(1, 4, '信息资源管理导论是入门必选，建立起整个信息管理的知识框架。'),
(2, 2, '数据思维课教会我用数据说话，数据治理章节尤其有启发。'),
(2, 40, 'SQL和ER建模是信息管理学生的硬技能，这门课必须学好。'),
(2, 46, '管理信息系统让我理解企业IT架构，ERP案例很有意思。'),
(3, 1, '知识组织和知识图谱是未来的方向，信息组织课打下好基础。'),
(3, 2, '统计思维部分内容再深入些会更好，但整体很推荐。'),
(3, 46, '决策支持系统那章很有用，学会了DSS的基本框架。');

-- ============================================================
-- 初始数据：知识点标注
-- ============================================================
INSERT INTO annotations (user_id, kp_id, tag, note) VALUES
-- alice 的标注
(1, 6,  '核心概念', '分类法是信息组织的基石，和主题法互补'),
(1, 13, '前沿方向', '知识图谱是当前最热门的研究方向，结合了本体和机器学习'),
(1, 23, '考试重点', '检索语言需要掌握分类语言和主题语言两大类'),
-- bob 的标注
(2, 16, '重要技能', '数据分析思维贯穿所有课程，Python/R 是必备工具'),
(2, 43, '必须掌握', 'SQL 的 SELECT/JOIN/GROUP BY 要熟练到肌肉记忆'),
(2, 45, '项目经验', '数据库设计三范式是面试高频考点'),
-- charlie 的标注
(3, 12, '理解加深', '知识组织和本体构建是语义网的基础，元数据很关键'),
(3, 50, '兴趣方向', 'DSS + 数据分析的结合可以做很多有趣的决策应用'),
(3, 34, '跨课关联', '知识管理和管理信息系统讲的 ERP 有交叉，可以对比学习');
