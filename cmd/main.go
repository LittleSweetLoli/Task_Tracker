package main

import (
	"context"
	"database/sql"
	"log/slog"
	appdb "mkkbasis_testtask/internal/database/sql"
	"os"
	"time"

	_ "github.com/go-sql-driver/mysql"
)

func main() {

	slog.SetDefault(slog.New(slog.NewTextHandler(os.Stdout, &slog.HandlerOptions{
		Level: slog.LevelInfo,
	})))

	dsn := "root:pass323@tcp(127.0.0.1:3306)/tasktracker?multiStatements=true"

	// TODO: Добавить ретрай с exponential backoff чтобы сервис мог запуститься
	// до того, как MySQL завершит инициализацию, внутри Docker Compose.
	// TODO: Заменить текущую миграцию на golang-migrate

	db, err := sql.Open("mysql", dsn)
	if err != nil {
		slog.Error("open database", "error", err)
		os.Exit(1)
	}
	//
	defer db.Close()

	db.SetMaxOpenConns(25)
	db.SetMaxIdleConns(10)
	db.SetConnMaxLifetime(5 * time.Minute)

	ctx := context.Background()

	if err = db.PingContext(ctx); err != nil {
		slog.Error("ping database", "error", err)
		os.Exit(1)
	}

	if err = appdb.RunMigrations(ctx, db); err != nil {
		slog.Error("run migrations", "error", err)
		os.Exit(1)
	}
	slog.Info("migrations applied successfully")
}
