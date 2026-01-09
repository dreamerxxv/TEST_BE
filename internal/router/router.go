package router

import (
	"net/http"
	"TEST_BE/internal/handler"
	"TEST_BE/internal/middleware"
)

func NewRouter(h *handler.ExamHandler) *http.ServeMux {
	mux := http.NewServeMux()

	mux.HandleFunc("/api/quizzes/start", middleware.Auth(h.StartQuiz))
	return mux
}
