SELECT
    u.user_id,
    u.username,
    q.quiz_id,
    q.title AS quiz_title,
    qa.attempt_id,
    qa.total_score AS nilai_akhir,
    qa.status AS attempt_status,
    q.passing_score,
    CASE
        WHEN qa.status <> 'graded' THEN 'Waiting for Assessment'
        WHEN qa.total_score >= q.passing_score THEN 'Lulus'
        ELSE 'Tidak Lulus'
    END AS status_kelulusan
FROM QuizAttempts qa
INNER JOIN Users u
    ON qa.user_id = u.user_id
INNER JOIN Quizzes q
    ON qa.quiz_id = q.quiz_id
WHERE u.role = 'student'
ORDER BY u.username, q.title, qa.start_time DESC;