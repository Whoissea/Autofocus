package middleware

import (
	"net/http"

	"github.com/pre-trust-platform/backend/internal/domain"
)

type contextKey string

const UserRoleKey contextKey = "user_role"

// RequireRole enforces RBAC for Clients vs CFPs on protected routes.
func RequireRole(allowed ...domain.Role) func(http.Handler) http.Handler {
	set := make(map[domain.Role]struct{}, len(allowed))
	for _, r := range allowed {
		set[r] = struct{}{}
	}
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			role, _ := r.Context().Value(UserRoleKey).(domain.Role)
			if _, ok := set[role]; !ok {
				http.Error(w, `{"error":"forbidden"}`, http.StatusForbidden)
				return
			}
			next.ServeHTTP(w, r)
		})
	}
}
