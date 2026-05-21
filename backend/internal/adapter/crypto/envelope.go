package crypto

// Envelope encrypts sensitive fields before PostgreSQL persistence.
// Reg S-P: customer financial information must be protected at rest.
// Production: integrate AWS KMS / GCP Cloud KMS via EncryptionKeyID.

type Envelope struct {
	KeyID string
	// key material loaded from HSM/KMS in production
}

// Encrypt returns AES-256-GCM ciphertext for storage in BYTEA columns.
func (e *Envelope) Encrypt(plaintext []byte) ([]byte, error) {
	// TODO: implement AES-256-GCM with per-field nonce
	return nil, nil
}

// Decrypt reverses Encrypt for authorized use cases only.
func (e *Envelope) Decrypt(ciphertext []byte) ([]byte, error) {
	return nil, nil
}
