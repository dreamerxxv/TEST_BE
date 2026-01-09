package dto

type SubmitAnswerRequest struct {
	AttemptID int         `json:"attempt_id"`
	Answers   []AnswerDTO `json:"answers"`
}

type AnswerDTO struct {
	QuestionID       int    `json:"question_id"`
	SelectedOptionID *int   `json:"selected_option_id,omitempty"`
	TextAnswer       string `json:"text_answer,omitempty"`
	FilePath         string `json:"file_path,omitempty"`
}
