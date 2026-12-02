package main

import (
	"database/sql"
	"errors"
	"fmt"
	"log"
	"net"
	"os"
	"time"

	"github.com/golang-migrate/migrate/v4"
	"github.com/golang-migrate/migrate/v4/database/postgres"
	_ "github.com/golang-migrate/migrate/v4/source/file"
	_ "github.com/lib/pq"
)

const connRetries = 30

func main() {
	log.SetFlags(log.LstdFlags | log.Lshortfile)
	if err := invokeMigration(); err != nil {
		log.Fatalln("Error invoking migration:", err)
	}
}

type envConfig struct {
	dbUser, dbHost, dbName, dbPort, dbPassword, migrationPath, direction, dbSSL, dbSSLRootCert string
}

func getEnvConfig() (*envConfig, error) {
	config := &envConfig{}

	envs := map[string]*string{
		"DB_USER":        &config.dbUser,
		"DB_HOST":        &config.dbHost,
		"DB_NAME":        &config.dbName,
		"DB_PORT":        &config.dbPort,
		"DB_PASSWORD":    &config.dbPassword,
		"MIGRATION_PATH": &config.migrationPath,
		"DIRECTION":      &config.direction,
		"DB_SSL":         &config.dbSSL,
		"DB_SSLROOTCERT": &config.dbSSLRootCert,
	}

	for key, valPtr := range envs {
		if val, present := os.LookupEnv(key); present {
			*valPtr = val
		} else if key != "DB_SSL" && key != "DB_SSLROOTCERT" {
			return nil, fmt.Errorf("ERROR: %s is not set", key)
		}
	}

	if config.direction != "up" && config.direction != "down" {
		return nil, errors.New("ERROR: DIRECTION variable accepts only two values: up or down")
	}

	return config, nil
}

func invokeMigration() error {
	config, err := getEnvConfig()
	if err != nil {
		return err
	}

	db, err := connectToDB(config)
	if err != nil {
		return err
	}
	defer db.Close()

	m, err := createMigrationInstance(db, config.migrationPath)
	if err != nil {
		return err
	}
	defer m.Close()

	log.Println("starting migration")
	if err := performMigration(m, config.direction); err != nil {
		return err
	}
	log.Println("migration done")

	return nil
}

func connectToDB(config *envConfig) (*sql.DB, error) {
	if config.dbSSL != "" {
		config.dbName += "?sslmode=" + config.dbSSL

		if config.dbSSLRootCert != "" {
			config.dbName += "&sslrootcert=" + config.dbSSLRootCert
		}
	}

	connStr := fmt.Sprintf(
		"postgres://%s:%s@%s/%s",
		config.dbUser,
		config.dbPassword,
		net.JoinHostPort(config.dbHost, config.dbPort),
		config.dbName,
	)

	db, err := sql.Open("postgres", connStr)
	if err != nil {
		return nil, fmt.Errorf("failed to open connection to DB: %w", err)
	}

	for i := 0; i < connRetries && err != nil; i++ {
		err = db.Ping()
		if err != nil {
			time.Sleep(100 * time.Millisecond)
		}
	}

	if err != nil {
		return nil, fmt.Errorf("failed to establish connection to DB: %w", err)
	}

	return db, nil
}

func createMigrationInstance(db *sql.DB, migrationPath string) (*migrate.Migrate, error) {
	newMigrationsSrc := fmt.Sprintf("/migrate/new-migrations/%s", migrationPath)
	migrationFullPath := fmt.Sprintf("file:///%s", newMigrationsSrc)

	driver, err := postgres.WithInstance(db, &postgres.Config{})
	if err != nil {
		return nil, fmt.Errorf("error while connecting to the database: %w", err)
	}

	m, err := migrate.NewWithDatabaseInstance(
		migrationFullPath,
		"postgres",
		driver,
	)

	if err != nil {
		return nil, fmt.Errorf("error during migration initialization: %w", err)
	}

	m.Log = &Logger{}

	return m, nil
}

func performMigration(m *migrate.Migrate, direction string) error {
	var err error

	switch direction {
	case "up":
		err = m.Up()
	case "down":
		err = m.Down()
	default:
		return fmt.Errorf("invalid migration direction: %s", direction)
	}

	if errors.Is(err, migrate.ErrNoChange) {
		log.Println("no changes found")
		return nil
	}
	if err != nil {
		return fmt.Errorf("error during migration: %w", err)
	}

	return nil
}

type Logger struct{}

func (l *Logger) Printf(format string, v ...interface{}) {
	fmt.Printf(format, v...)
}

func (l *Logger) Verbose() bool {
	return false
}
