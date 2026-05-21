package domain

import "time"

// ComplianceEventType enumerates auditable advisor–client interactions.
// FINRA Rule 4511: retain books and records of communications and transactions.
type ComplianceEventType string

const (
	EventMatchCreated            ComplianceEventType = "match_created"
	EventMessageSent             ComplianceEventType = "message_sent"
	EventDisclosureAcknowledged  ComplianceEventType = "disclosure_acknowledged"
	EventBankLinkCompleted       ComplianceEventType = "bank_link_completed"
	EventScenarioShared          ComplianceEventType = "scenario_shared"
)

// ComplianceLog is an append-only audit record; never update or delete.
type ComplianceLog struct {
	ID          string
	EventType   ComplianceEventType
	ActorUserID string
	ClientID    string
	CFPID       string
	MatchID     string
	Payload     map[string]interface{}
	LogHash     string
	PrevLogHash string
	CreatedAt   time.Time
}

// ComplianceLogger appends immutable compliance records for every regulated exchange.
type ComplianceLogger interface {
	Append(ctx interface{}, log *ComplianceLog) error
}
