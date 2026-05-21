package matching

import (
	"github.com/pre-trust-platform/backend/internal/domain"
)

// Weights for Pre-Trust algorithm v1 (sum = 1.0).
const (
	weightLifeStage      = 0.35
	weightGoals          = 0.40
	weightCommunication  = 0.25
	AlgorithmVersion     = "pre_trust_v1"
)

// Input captures client and CFP attributes for scoring.
type Input struct {
	ClientLifeStage       domain.LifeStage
	ClientGoals           []domain.FinancialGoal
	ClientCommStyle       domain.CommunicationStyle
	CFPCommStyle          domain.CommunicationStyle
	CFPSpecialties        []domain.FinancialGoal
	CFPYearsExperience    int
}

// Score computes the weighted Pre-Trust composite and factor breakdown.
// Every match creation must append ComplianceLogs (FINRA 4511).
func Score(in Input) (preTrust float64, life, goals, comm float64, factors map[string]interface{}) {
	life = scoreLifeStage(in.ClientLifeStage, in.CFPYearsExperience)
	goals = scoreGoalsOverlap(in.ClientGoals, in.CFPSpecialties)
	comm = scoreCommunication(in.ClientCommStyle, in.CFPCommStyle)
	preTrust = weightLifeStage*life + weightGoals*goals + weightCommunication*comm
	factors = map[string]interface{}{
		"algorithm_version": AlgorithmVersion,
		"weights": map[string]float64{
			"life_stage":     weightLifeStage,
			"goals":          weightGoals,
			"communication":  weightCommunication,
		},
		"inputs": map[string]interface{}{
			"client_life_stage": string(in.ClientLifeStage),
			"client_goals":      in.ClientGoals,
			"client_comm_style": string(in.ClientCommStyle),
			"cfp_comm_style":    string(in.CFPCommStyle),
			"cfp_specialties":   in.CFPSpecialties,
		},
		"scores": map[string]float64{
			"life_stage":    life,
			"goals":         goals,
			"communication": comm,
			"pre_trust":     preTrust,
		},
	}
	return
}

func scoreLifeStage(stage domain.LifeStage, years int) float64 {
	// Simplified v1: experience bands vs life stage; refine in iteration 2.
	switch stage {
	case domain.LifeStageEarlyCareer:
		if years >= 3 && years <= 15 {
			return 0.9
		}
	case domain.LifeStageRetirement, domain.LifeStagePreRetirement:
		if years >= 10 {
			return 0.95
		}
	default:
		if years >= 5 {
			return 0.85
		}
	}
	return 0.5
}

func scoreGoalsOverlap(clientGoals, cfpSpecialties []domain.FinancialGoal) float64 {
	if len(clientGoals) == 0 || len(cfpSpecialties) == 0 {
		return 0.0
	}
	set := make(map[domain.FinancialGoal]struct{}, len(cfpSpecialties))
	for _, g := range cfpSpecialties {
		set[g] = struct{}{}
	}
	var overlap int
	for _, g := range clientGoals {
		if _, ok := set[g]; ok {
			overlap++
		}
	}
	return float64(overlap) / float64(len(clientGoals))
}

func scoreCommunication(client, cfp domain.CommunicationStyle) float64 {
	if client == cfp {
		return 1.0
	}
	// Adjacent styles partial credit
	pairs := map[domain.CommunicationStyle]map[domain.CommunicationStyle]float64{
		domain.StyleCollaborativeEducational: {
			domain.StyleRelationshipFocused: 0.75,
			domain.StyleDirectAnalytical:    0.6,
		},
	}
	if m, ok := pairs[client]; ok {
		if s, ok := m[cfp]; ok {
			return s
		}
	}
	return 0.4
}
