package domain

import "time"

// ScenarioStrategyType maps to tax-advantaged planning modules in the UI.
type ScenarioStrategyType string

const (
	StrategyTraditionalIRA    ScenarioStrategyType = "traditional_ira"
	StrategyRothIRA           ScenarioStrategyType = "roth_ira"
	Strategy401k              ScenarioStrategyType = "401k"
	StrategyTaxLossHarvesting ScenarioStrategyType = "tax_loss_harvesting"
)

// ScenarioPlan is a modular financial model owned by the client.
type ScenarioPlan struct {
	ID               string
	ClientID         string
	MatchID          string
	Name             string
	SharedWithCFP    bool
	CreatedByUserID  string
	CreatedAt        time.Time
}
