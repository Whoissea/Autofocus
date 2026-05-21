package domain

import "time"

// LifeStage supports Pre-Trust matching on client life-cycle phase.
type LifeStage string

const (
	LifeStageEarlyCareer    LifeStage = "early_career"
	LifeStageMidCareer      LifeStage = "mid_career"
	LifeStagePreRetirement  LifeStage = "pre_retirement"
	LifeStageRetirement     LifeStage = "retirement"
	LifeStageLegacyPlanning LifeStage = "legacy_planning"
)

// Client represents a retail marketplace participant.
// PII fields are ciphertext at the persistence layer (Reg S-P).
type Client struct {
	ID        string
	UserID    string
	LifeStage LifeStage
	Goals     []FinancialGoal
	CreatedAt time.Time
}

// FinancialGoal aligns with client_financial_goals for matching weights.
type FinancialGoal string
