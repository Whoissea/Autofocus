package domain

import "time"

// LinkedAccount stores Plaid access tokens only — never user bank credentials.
// View-only flag enforces planning use case (no payment initiation).
type LinkedAccount struct {
	ID               string
	ClientID         string
	PlaidItemID      string
	AccessTokenEnc   []byte
	EncryptionKeyID  string
	InstitutionName  string
	Status           string
	ViewOnly         bool
	ConsentVersion   string
	ConsentGivenAt   time.Time
	CreatedAt        time.Time
}

// LinkedAccountRepository persists encrypted tokens and balance snapshots.
type LinkedAccountRepository interface {
	Save(ctx interface{}, account *LinkedAccount) error
	FindByClientID(ctx interface{}, clientID string) ([]*LinkedAccount, error)
	Revoke(ctx interface{}, id string) error
}
