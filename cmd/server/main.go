package main

import (
	"fmt"
	"net/http"
	"TEST_BE/internal/router"
)

func main() {
	r := router.NewRouter(nil)

	fmt.Println("Server running on :8080")
	http.ListenAndServe(":8080", r)
}
