package domain

import "time"

// MatchStatus tracks marketplace relationship lifecycle.
type MatchStatus string

const (
	MatchProposed       MatchStatus = "proposed"
	MatchClientAccepted MatchStatus = "client_accepted"
	MatchCFPAccepted    MatchStatus = "cfp_accepted"
	MatchActive         MatchStatus = "active"
	MatchDeclined       MatchStatus = "declined"
	MatchTerminated     MatchStatus = "terminated"
)

// Match is a Pre-Trust weighted pairing between client and CFP.
// Scores must be logged to ComplianceLogs on creation (FINRA 4511).
type Match struct {
	ID                string
	ClientID          string
	CFPID             string
	Status            MatchStatus
	PreTrustScore     float64
	LifeStageScore    float64
	GoalsScore        float64
	CommunicationScore float64
	AlgorithmVersion  string
	CreatedAt         time.Time
}

// MatchRepository persists matches and immutable score snapshots.
type MatchRepository interface {
	Create(ctx interface{}, m *Match, factors map[string]interface{}) error
	FindByID(ctx interface{}, id string) (*Match, error)
}
