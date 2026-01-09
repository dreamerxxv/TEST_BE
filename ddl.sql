CREATE TABLE Users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL UNIQUE,
    email NVARCHAR(100) NOT NULL UNIQUE,
    password_hash NVARCHAR(255) NOT NULL, 
    role NVARCHAR(20) NOT NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),

    CONSTRAINT CK_Users_Role CHECK (role IN ('student', 'teacher', 'admin'))
);
GO

CREATE TABLE Quizzes (
    quiz_id INT IDENTITY(1,1) PRIMARY KEY,
    creator_id INT NOT NULL,
    title NVARCHAR(200) NOT NULL,
    description NVARCHAR(MAX) NULL,
    time_limit_minutes INT DEFAULT 0, 
    max_retakes INT DEFAULT 1, 
    passing_score INT DEFAULT 60,
    is_active BIT DEFAULT 0,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),

    CONSTRAINT FK_Quizzes_Users FOREIGN KEY (creator_id) REFERENCES Users(user_id)
);
GO

CREATE TABLE Questions (
    question_id INT IDENTITY(1,1) PRIMARY KEY,
    quiz_id INT NOT NULL,
    question_text NVARCHAR(MAX) NOT NULL,
    question_type NVARCHAR(20) NOT NULL,
    points INT DEFAULT 10,
    order_sequence INT NOT NULL,

    CONSTRAINT FK_Questions_Quizzes FOREIGN KEY (quiz_id) REFERENCES Quizzes(quiz_id) ON DELETE CASCADE,
    CONSTRAINT CK_Questions_Type CHECK (question_type IN ('multiple_choice', 'essay', 'file_upload'))
);
GO

CREATE TABLE QuestionOptions (
    option_id INT IDENTITY(1,1) PRIMARY KEY,
    question_id INT NOT NULL,
    option_text NVARCHAR(MAX) NOT NULL,
    is_correct BIT DEFAULT 0,
    CONSTRAINT FK_Options_Questions FOREIGN KEY (question_id) REFERENCES Questions(question_id) ON DELETE CASCADE
);
GO

CREATE TABLE QuizAttempts (
    attempt_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    quiz_id INT NOT NULL,
    start_time DATETIME2 DEFAULT GETDATE(),
    end_time DATETIME2 NULL,
    total_score DECIMAL(5,2) DEFAULT 0,
    status NVARCHAR(20) DEFAULT 'in_progress',

    CONSTRAINT FK_Attempts_Users FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CONSTRAINT FK_Attempts_Quizzes FOREIGN KEY (quiz_id) REFERENCES Quizzes(quiz_id),
    CONSTRAINT CK_Attempts_Status CHECK (status IN ('in_progress', 'submitted', 'graded'))
);
GO

CREATE TABLE StudentAnswers (
    answer_id INT IDENTITY(1,1) PRIMARY KEY,
    attempt_id INT NOT NULL,
    question_id INT NOT NULL,
    selected_option_id INT NULL,
    text_answer NVARCHAR(MAX) NULL,
    file_path NVARCHAR(500) NULL,  
    score_awarded DECIMAL(5,2) DEFAULT 0, 
    feedback NVARCHAR(MAX) NULL,

    CONSTRAINT FK_Answers_Attempts FOREIGN KEY (attempt_id) REFERENCES QuizAttempts(attempt_id) ON DELETE CASCADE,
    CONSTRAINT FK_Answers_Questions FOREIGN KEY (question_id) REFERENCES Questions(question_id),
    CONSTRAINT FK_Answers_Options FOREIGN KEY (selected_option_id) REFERENCES QuestionOptions(option_id)
);
GO

CREATE INDEX IX_QuizAttempts_User_Quiz ON QuizAttempts(user_id, quiz_id);

CREATE INDEX IX_Questions_QuizID ON Questions(quiz_id);

CREATE INDEX IX_Options_QuestionID ON QuestionOptions(question_id);

CREATE INDEX IX_StudentAnswers_AttemptID ON StudentAnswers(attempt_id);

CREATE OR ALTER PROCEDURE sp_GetStudentQuizHistory
    @user_id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        q.title AS QuizTitle,
        qa.attempt_id,
        qa.start_time,
        qa.end_time,
        qa.total_score,
        qa.status,
        CASE 
            WHEN qa.total_score >= q.passing_score THEN 'Passed'
            ELSE 'Failed'
        END AS PassStatus
    FROM QuizAttempts qa
    INNER JOIN Quizzes q ON qa.quiz_id = q.quiz_id
    WHERE qa.user_id = @user_id
    ORDER BY qa.start_time DESC;
END;
GO

CREATE OR ALTER PROCEDURE sp_StartQuizAttempt
    @user_id INT,
    @quiz_id INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @max_retakes INT;
    DECLARE @current_attempts INT;
    DECLARE @is_active BIT;
    DECLARE @available_from DATETIME2;
    DECLARE @available_until DATETIME2;
    
    SELECT 
        @max_retakes = max_retakes,
        @is_active = is_active,
        @available_from = available_from,
        @available_until = available_until
    FROM Quizzes
    WHERE quiz_id = @quiz_id;

    IF @is_active IS NULL OR @is_active = 0
    BEGIN
        THROW 51000, 'Error: Quiz not found or inactive.', 1;
        RETURN;
    END

    DECLARE @now DATETIME2 = GETDATE();
    IF (@available_from IS NOT NULL AND @now < @available_from) OR 
       (@available_until IS NOT NULL AND @now > @available_until)
    BEGIN
        THROW 51001, 'Error: Quiz is not currently available.', 1;
        RETURN;
    END

    SELECT @current_attempts = COUNT(*) 
    FROM QuizAttempts 
    WHERE user_id = @user_id AND quiz_id = @quiz_id;

    IF @max_retakes > 0 AND @current_attempts >= @max_retakes
    BEGIN
        THROW 51002, 'Error: Maximum retake limit reached.', 1;
        RETURN;
    END

    INSERT INTO QuizAttempts (user_id, quiz_id, start_time, status)
    OUTPUT Inserted.attempt_id, Inserted.start_time
    VALUES (@user_id, @quiz_id, @now, 'in_progress');
END;
GO