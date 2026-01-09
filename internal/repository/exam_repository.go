package repository

import (
	"context"
	"TEST_BE/internal/domain"
)

type ExamRepository interface {
	StartQuizAttempt(ctx context.Context, userID, quizID int) (*domain.QuizAttempt, error)
	GetStudentHistory(ctx context.Context, userID int) ([]domain.StudentHistoryDTO, error)
}
