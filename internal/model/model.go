package model

import (
	"encoding/json"
	"time"
)

type TaskStatus string

const (
	TaskStatusTodo       TaskStatus = "todo"
	TaskStatusInProgress TaskStatus = "in_progress"
	TaskStatusDone       TaskStatus = "done"
	TaskStatusCancelled  TaskStatus = "cancelled"
)

type TeamRole string

const (
	TeamRoleOwner  TeamRole = "owner"
	TeamRoleAdmin  TeamRole = "admin"
	TeamRoleMember TeamRole = "member"
)

type User struct {
	ID           uint64
	Email        string // Валидация на уровне БД?
	PasswordHash string
	Name         string
	CreatedAt    time.Time
}

type Team struct {
	ID        uint64
	Name      string
	CreatedBy uint64
	CreatedAt time.Time
}

type TeamMember struct {
	TeamId uint64
	UserId uint64
	Role   TeamRole
}

type Task struct {
	ID          uint64
	TeamId      uint64
	Title       string
	Description string
	Status      TaskStatus
	CreatedBy   uint64
	AssigneeId  *uint64
	CreatedAt   time.Time
	UpdatedAt   time.Time
	ClosedAt    *time.Time
	Version     uint64
}

type TaskHistory struct {
	ID        uint64
	TaskId    uint64
	ChangedBy uint64
	Changes   json.RawMessage
	CreatedAt time.Time
}

type TaskComment struct {
	ID        uint64
	TaskId    uint64
	UserId    uint64
	Content   string
	CreatedAt time.Time
}
