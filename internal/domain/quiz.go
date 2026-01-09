package domain

import "time"

type Quiz struct {
	ID               int
	Title            string
	Description      string
	TimeLimitMinutes int
	MaxRetakes       int
	IsActive         bool
	AvailableFrom    time.Time
	AvailableUntil   time.Time
}
