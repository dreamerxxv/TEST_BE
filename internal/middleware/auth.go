package middleware

import (
	"context"
	"net/http"
)

func Auth(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx := r.Context()
		ctx = context.WithValue(ctx, "user_id", 1)
		next(w, r.WithContext(ctx))
	}
}
