package domain

import "time"

// Disclosure supports Reg BI transparent advisor profiles (Form ADV Part 2).
type Disclosure struct {
	ID            string
	CFPID         string
	Category      string
	Title         string
	Summary       string
	DocumentURL   string
	DocumentHash  string
	EffectiveDate time.Time
	Version       int
}
