package compliance

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"

	"github.com/pre-trust-platform/backend/internal/domain"
)

// Service appends immutable compliance records for regulated data exchanges.
type Service struct {
	repo domain.ComplianceLogger
}

func NewService(repo domain.ComplianceLogger) *Service {
	return &Service{repo: repo}
}

// RecordMatchCreated logs marketplace pairing (FINRA 4511 books/records).
func (s *Service) RecordMatchCreated(ctx interface{}, actorID string, m *domain.Match, factors map[string]interface{}) error {
	payload, _ := json.Marshal(map[string]interface{}{
		"match_id":          m.ID,
		"pre_trust_score":   m.PreTrustScore,
		"algorithm_version": m.AlgorithmVersion,
		"factors":           factors,
	})
	return s.append(ctx, domain.EventMatchCreated, actorID, m, payload, "")
}

func (s *Service) append(ctx interface{}, event domain.ComplianceEventType, actorID string, m *domain.Match, payload []byte, prevHash string) error {
	hash := sha256.Sum256(append(payload, []byte(prevHash)...))
	log := &domain.ComplianceLog{
		EventType:   event,
		ActorUserID: actorID,
		ClientID:    m.ClientID,
		CFPID:       m.CFPID,
		MatchID:     m.ID,
		LogHash:     hex.EncodeToString(hash[:]),
		PrevLogHash: prevHash,
	}
	var p map[string]interface{}
	_ = json.Unmarshal(payload, &p)
	log.Payload = p
	return s.repo.Append(ctx, log)
}
