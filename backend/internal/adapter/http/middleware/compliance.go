package middleware

import (
	"net/http"
)

// ComplianceCapture wraps handlers to ensure advisor–client exchanges
// are logged to ComplianceLogs (FINRA 4511 / SEC recordkeeping).
func ComplianceCapture(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// TODO: inject compliance.Service; log after successful response
		next.ServeHTTP(w, r)
	})
}
