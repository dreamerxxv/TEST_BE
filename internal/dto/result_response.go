package dto

import "time"

// ResultResponse
// Digunakan untuk response endpoint:
// GET /api/attempts/{attempt_id}/result
type ResultResponse struct {
	AttemptID  int       `json:"attempt_id"`
	QuizTitle  string    `json:"quiz_title"`
	TotalScore float64   `json:"total_score"`
	Status     string    `json:"status"` // submitted / graded
	Passed     bool      `json:"passed"`
	FinishedAt time.Time `json:"finished_at"`
}
