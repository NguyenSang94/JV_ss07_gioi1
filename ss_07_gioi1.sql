CREATE TABLE post (
                      post_id SERIAL PRIMARY KEY,
                      user_id INT NOT NULL,
                      content TEXT,
                      tags TEXT[],
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                      is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
                           user_id INT NOT NULL,
                           post_id INT NOT NULL,
                           liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                           PRIMARY KEY (user_id, post_id)
);

SELECT * FROM post
WHERE is_public = TRUE
  AND content ILIKE '%du lịch%';
--Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
--So sánh hiệu suất trước và sau khi tạo chỉ mục
CREATE INDEX idx_post_lower_content
    ON post (LOWER(content));
SELECT * FROM post
WHERE is_public = TRUE
  AND LOWER(content) LIKE '%du lịch%';
EXPLAIN ANALYZE
SELECT * FROM post
WHERE is_public = TRUE
  AND LOWER(content) LIKE '%du lịch%';
--Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags):
CREATE INDEX idx_post_tags_gin
    ON post USING GIN (tags);
EXPLAIN ANALYZE
SELECT * FROM post
WHERE tags @> ARRAY['travel'];
--Tối ưu hóa truy vấn tìm bài đăng mới trong 7 ngày gần nhất
SELECT * FROM post
WHERE is_public = TRUE
  AND created_at >= NOW() - INTERVAL '7 days';
CREATE INDEX idx_post_recent_public
    ON post (created_at DESC)
    WHERE is_public = TRUE;
EXPLAIN ANALYZE
SELECT * FROM post
WHERE is_public = TRUE
  AND created_at >= NOW() - INTERVAL '7 days';
--Phân tích chỉ mục tổng hợp (Composite Index):
SELECT * FROM post
WHERE user_id IN (2, 5, 9)
ORDER BY created_at DESC;
CREATE INDEX idx_post_user_created
    ON post (user_id, created_at DESC);
EXPLAIN ANALYZE
SELECT * FROM post
WHERE user_id IN (2, 5, 9)
ORDER BY created_at DESC;
