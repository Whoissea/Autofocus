package domain

import "time"

// CFP is a certified financial planner on the marketplace.
// CRD and firm data are encrypted at rest (FINRA registration tracking).
type CFP struct {
	ID                 string
	UserID             string
	CommunicationStyle CommunicationStyle
	Specialties        []FinancialGoal
	IsFiduciary        bool
	VerificationStatus string
	CreatedAt          time.Time
}

// CommunicationStyle supports Pre-Trust communication compatibility scoring.
type CommunicationStyle string

const (
	StyleDirectAnalytical       CommunicationStyle = "direct_analytical"
	StyleCollaborativeEducational CommunicationStyle = "collaborative_educational"
	StyleRelationshipFocused    CommunicationStyle = "relationship_focused"
	StyleHandsOffPeriodic       CommunicationStyle = "hands_off_periodic"
)
