package domain

import "time"

// Role implements RBAC: Clients vs CFPs vs compliance staff.
// SEC/FINRA: segregate advisor and client data access by role.
type Role string

const (
	RoleClient            Role = "client"
	RoleCFP               Role = "cfp"
	RoleAdmin             Role = "admin"
	RoleComplianceOfficer Role = "compliance_officer"
)

// User is the authenticated identity; role drives authorization checks.
type User struct {
	ID        string
	EmailHash []byte
	Role      Role
	Status    string
	CreatedAt time.Time
}
