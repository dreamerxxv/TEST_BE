package config

import (
	"context"
	"database/sql"
	"log"
	"time"

	_ "github.com/microsoft/go-mssqldb"
)

func NewDatabase() *sql.DB {
	connString := "server=localhost;user id=sa;password=YourPassword123;database=ExamDB;"

	db, err := sql.Open("sqlserver", connString)
	if err != nil {
		log.Fatal("Error creating connection pool:", err)
	}

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := db.PingContext(ctx); err != nil {
		log.Fatal("Database connection failed:", err)
	}

	log.Println("Connected to SQL Server")
	return db
}
