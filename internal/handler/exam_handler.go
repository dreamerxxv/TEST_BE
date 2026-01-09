package handler

import (
	"TEST_BE/internal/dto"
	"TEST_BE/internal/repository"
	"encoding/json"
	"net/http"
	"time"
)

type ExamHandler struct {
	Repo repository.ExamRepository
}

func NewExamHandler(r repository.ExamRepository) *ExamHandler {
	return &ExamHandler{Repo: r}
}

func (h *ExamHandler) StartQuiz(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]string{
		"message": "Start Quiz",
	})
}

func (h *ExamHandler) GetResult(w http.ResponseWriter, r *http.Request) {
	resp := dto.ResultResponse{
		AttemptID:  123,
		QuizTitle:  "Ujian Matematika Dasar",
		TotalScore: 85.5,
		Status:     "graded",
		Passed:     true,
		FinishedAt: time.Now(),
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(resp)
}
