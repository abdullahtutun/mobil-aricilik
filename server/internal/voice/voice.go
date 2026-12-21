// Package voice is POST /api/app/voice/interpret: the voice assistant's
// online fallback. The app understands commands on the phone with its own
// rules; only when they cannot understand a sentence and the phone is
// online does it send the sentence here. A language model turns it into the
// same command the phone's parser produces (Interpretation). The app still
// opens a form with it and the beekeeper confirms; nothing is written here.
//
// Body: { text, language: "tr"|"en", today: "YYYY-MM-DD" }. Answer: an
// Interpretation. The sentence is not stored or logged.
//
// Without ANTHROPIC_API_KEY the route answers 503 (CodeConfig) and the app
// keeps its own "didn't understand". A user gets at most RateLimit
// interpretations per RateWindow (429, CodeRateLimit).
package voice

import (
	"context"
	"errors"
	"net/http"
	"strings"
	"sync"
	"time"
	"unicode/utf8"

	"github.com/abdullahtutun/mobil-aricilik/server/internal/auth"
	"github.com/pocketbase/pocketbase/apis"
	"github.com/pocketbase/pocketbase/core"
)

// Route is the interpretation route.
const Route = "/api/app/voice/interpret"

// Error codes in the JSON body's data.code.
const (
	CodeBadRequest = "bad_request"
	// CodeConfig (503): ANTHROPIC_API_KEY is not set.
	CodeConfig = "config"
	// CodeRateLimit (429): the user's interpretations in this window are
	// used up.
	CodeRateLimit = "rate_limit"
	// CodeUpstream (502): the model did not answer or answered nonsense.
	CodeUpstream = "upstream"
)

const (
	// MaxTextLength is the longest sentence accepted, in characters; a
	// spoken command is a sentence or two.
	MaxTextLength = 500
	// RateLimit interpretations per user per RateWindow.
	RateLimit  = 60
	RateWindow = time.Hour
	// requestTimeout bounds one model call; the app gives up sooner.
	requestTimeout = 20 * time.Second
)

// Request is the route's body.
type Request struct {
	Text     string `json:"text"`
	Language string `json:"language"`
	Today    string `json:"today"`
}

// Interpreter turns a sentence into a command. ClaudeInterpreter is the
// real one; tests pass a fake.
type Interpreter interface {
	Interpret(ctx context.Context, req Request) (Interpretation, error)
}

// Options configure the route. A nil Interpreter turns the feature off.
type Options struct {
	Interpreter Interpreter
	// Now is the clock; time.Now when nil.
	Now func() time.Time
}

// Register binds the route.
func Register(app core.App, opts Options) {
	if opts.Now == nil {
		opts.Now = time.Now
	}
	h := &handler{opts: opts, used: map[string][]time.Time{}}
	app.OnServe().BindFunc(func(se *core.ServeEvent) error {
		se.Router.POST(Route, h.serve).Bind(apis.RequireAuth(auth.UsersCollection))
		return se.Next()
	})
}

type handler struct {
	opts Options
	mu   sync.Mutex
	used map[string][]time.Time
}

func (h *handler) serve(e *core.RequestEvent) error {
	if h.opts.Interpreter == nil {
		return apiError(e, http.StatusServiceUnavailable, CodeConfig, "voice interpretation is off")
	}
	var req Request
	if err := e.BindBody(&req); err != nil {
		return badRequest(e)
	}
	req.Text = strings.TrimSpace(req.Text)
	if req.Text == "" || utf8.RuneCountInString(req.Text) > MaxTextLength ||
		(req.Language != "tr" && req.Language != "en") {
		return badRequest(e)
	}
	if _, err := time.Parse(time.DateOnly, req.Today); err != nil {
		return badRequest(e)
	}
	if !h.allow(e.Auth.Id) {
		return apiError(e, http.StatusTooManyRequests, CodeRateLimit, "too many voice interpretations")
	}

	ctx, cancel := context.WithTimeout(e.Request.Context(), requestTimeout)
	defer cancel()
	result, err := h.opts.Interpreter.Interpret(ctx, req)
	if err != nil {
		// The sentence is never logged; only that the call failed.
		e.App.Logger().Warn("voice interpretation failed", "error", errorKind(err))
		return apiError(e, http.StatusBadGateway, CodeUpstream, "voice interpretation failed")
	}
	return e.JSON(http.StatusOK, result.Normalized())
}

// allow counts one interpretation for userID; false when the window's
// limit is reached.
func (h *handler) allow(userID string) bool {
	h.mu.Lock()
	defer h.mu.Unlock()
	now := h.opts.Now()
	since := now.Add(-RateWindow)
	recent := h.used[userID][:0]
	for _, at := range h.used[userID] {
		if at.After(since) {
			recent = append(recent, at)
		}
	}
	if len(recent) >= RateLimit {
		h.used[userID] = recent
		return false
	}
	h.used[userID] = append(recent, now)
	return true
}

func badRequest(e *core.RequestEvent) error {
	return apiError(e, http.StatusBadRequest, CodeBadRequest, "invalid voice request")
}

// errorKind names an error without its text (which may quote the input).
func errorKind(err error) string {
	switch {
	case errors.Is(err, context.DeadlineExceeded):
		return "timeout"
	case errors.Is(err, ErrRefused):
		return "refused"
	case errors.Is(err, ErrBadOutput):
		return "bad_output"
	default:
		return "api"
	}
}

// apiError is the app routes' error body, with the code in data.code.
func apiError(e *core.RequestEvent, status int, code, message string) error {
	return e.JSON(status, auth.ErrorBody{Status: status, Message: message, Data: auth.ErrorData{Code: code}})
}
