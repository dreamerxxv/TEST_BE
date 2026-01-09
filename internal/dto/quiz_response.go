package dto

import "time"

type StartQuizResponse struct {
	AttemptID     int                `json:"attempt_id"`
	QuizTitle     string             `json:"quiz_title"`
	TimeLimitMins int                `json:"time_limit_minutes"`
	StartTime     time.Time          `json:"start_time"`
	Questions     []QuestionResponse `json:"questions"`
}

type QuestionResponse struct {
	ID      int              `json:"question_id"`
	Text    string           `json:"question_text"`
	Type    string           `json:"question_type"`
	Points  int              `json:"points"`
	Options []OptionResponse `json:"options,omitempty"`
}

type OptionResponse struct {
	ID   int    `json:"option_id"`
	Text string `json:"option_text"`
}
