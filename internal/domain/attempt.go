package domain

import "time"

type QuizAttempt struct {
	ID         int
	UserID     int
	QuizID     int
	StartTime  time.Time
	EndTime    *time.Time
	TotalScore float64
	Status     string
}

type StudentHistoryDTO struct {
	QuizTitle  string
	AttemptID  int
	StartTime  time.Time
	EndTime    *time.Time
	TotalScore float64
	Status     string
	PassStatus string
}
