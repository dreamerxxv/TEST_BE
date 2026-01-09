package repository

import (
	"TEST_BE/internal/domain"
	"context"
	"database/sql"
	"fmt"
)

type sqlExamRepository struct {
	db *sql.DB
}

func (r *sqlExamRepository) GetStudentHistory(
	ctx context.Context,
	userID int,
) ([]domain.StudentHistoryDTO, error) {

	query := `EXEC sp_GetStudentQuizHistory @user_id = @p1`

	rows, err := r.db.QueryContext(ctx, query, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var history []domain.StudentHistoryDTO

	for rows.Next() {
		var h domain.StudentHistoryDTO
		err := rows.Scan(
			&h.QuizTitle,
			&h.AttemptID,
			&h.StartTime,
			&h.EndTime,
			&h.TotalScore,
			&h.Status,
			&h.PassStatus,
		)
		if err != nil {
			return nil, err
		}
		history = append(history, h)
	}

	return history, nil
}


func NewExamRepository(db *sql.DB) ExamRepository {
	return &sqlExamRepository{db: db}
}

func (r *sqlExamRepository) StartQuizAttempt(
	ctx context.Context,
	userID, quizID int,
) (*domain.QuizAttempt, error) {

	row := r.db.QueryRowContext(
		ctx,
		`EXEC sp_StartQuizAttempt @user_id=@p1, @quiz_id=@p2`,
		userID, quizID,
	)

	attempt := domain.QuizAttempt{
		UserID: userID,
		QuizID: quizID,
		Status: domain.StatusInProgress,
	}

	if err := row.Scan(&attempt.ID, &attempt.StartTime); err != nil {
		return nil, fmt.Errorf("gagal memulai kuis: %w", err)
	}

	return &attempt, nil
}
