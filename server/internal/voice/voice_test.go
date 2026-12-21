package voice_test

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/abdullahtutun/mobil-aricilik/server/internal/voice"
	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

type fakeInterpreter struct {
	result voice.Interpretation
	err    error
	calls  []voice.Request
}

func (f *fakeInterpreter) Interpret(_ context.Context, req voice.Request) (voice.Interpretation, error) {
	f.calls = append(f.calls, req)
	return f.result, f.err
}

type fixture struct {
	app   *tests.TestApp
	token string
	now   time.Time
}

func newFixture(t *testing.T, interpreter voice.Interpreter) *fixture {
	t.Helper()
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(app.Cleanup)
	f := &fixture{app: app, now: time.Date(2026, 12, 22, 9, 0, 0, 0, time.UTC)}
	voice.Register(app, voice.Options{
		Interpreter: interpreter,
		Now:         func() time.Time { return f.now },
	})
	users, err := app.FindCollectionByNameOrId("users")
	if err != nil {
		t.Fatal(err)
	}
	u := core.NewRecord(users)
	u.SetEmail("arici@test.local")
	u.SetPassword("1234567890")
	if err := app.Save(u); err != nil {
		t.Fatal(err)
	}
	if f.token, err = u.NewAuthToken(); err != nil {
		t.Fatal(err)
	}
	return f
}

func (f *fixture) call(t *testing.T, signedIn bool, body string, wantStatus int, wantContent ...string) {
	t.Helper()
	headers := map[string]string{"Content-Type": "application/json"}
	if signedIn {
		headers["Authorization"] = f.token
	}
	if wantContent == nil {
		wantContent = []string{""}
	}
	s := tests.ApiScenario{
		Name:                  "POST " + voice.Route + " " + body,
		Method:                http.MethodPost,
		URL:                   voice.Route,
		Body:                  strings.NewReader(body),
		Headers:               headers,
		ExpectedStatus:        wantStatus,
		ExpectedContent:       wantContent,
		TestAppFactory:        func(testing.TB) *tests.TestApp { return f.app },
		DisableTestAppCleanup: true,
	}
	s.Test(t)
}

const valid = `{"text":"kovanlara mama verdim","language":"tr","today":"2026-12-22"}`

func ptr[T any](v T) *T { return &v }

func TestRoute(t *testing.T) {
	fake := &fakeInterpreter{result: voice.Interpretation{
		Kind:        voice.KindFeed,
		WholeApiary: true,
		FeedingKind: ptr("bee_cake"),
		QueenState:  ptr("seen"), // not a feed field: dropped
	}}
	f := newFixture(t, fake)

	f.call(t, false, valid, http.StatusUnauthorized)
	f.call(t, true, valid, http.StatusOK,
		`"kind":"feed"`, `"whole_apiary":true`, `"feeding_kind":"bee_cake"`, `"queen_state":null`)
	if len(fake.calls) != 1 || fake.calls[0].Text != "kovanlara mama verdim" || fake.calls[0].Today != "2026-12-22" {
		t.Errorf("calls %+v", fake.calls)
	}

	for _, body := range []string{
		`{"text":"","language":"tr","today":"2026-12-22"}`,
		`{"text":"x","language":"de","today":"2026-12-22"}`,
		`{"text":"x","language":"tr","today":"yarın"}`,
		`{"text":"` + strings.Repeat("a", voice.MaxTextLength+1) + `","language":"tr","today":"2026-12-22"}`,
		`not json`,
	} {
		f.call(t, true, body, http.StatusBadRequest, `"code":"bad_request"`)
	}
}

func TestRouteOffWithoutKey(t *testing.T) {
	f := newFixture(t, nil)
	f.call(t, true, valid, http.StatusServiceUnavailable, `"code":"config"`)
}

func TestUpstreamError(t *testing.T) {
	f := newFixture(t, &fakeInterpreter{err: voice.ErrBadOutput})
	f.call(t, true, valid, http.StatusBadGateway, `"code":"upstream"`)
}

func TestRateLimit(t *testing.T) {
	f := newFixture(t, &fakeInterpreter{result: voice.Interpretation{Kind: voice.KindUnknown}})
	for range voice.RateLimit {
		f.call(t, true, valid, http.StatusOK)
	}
	f.call(t, true, valid, http.StatusTooManyRequests, `"code":"rate_limit"`)
	f.now = f.now.Add(voice.RateWindow + time.Minute)
	f.call(t, true, valid, http.StatusOK)
}

func TestNormalized(t *testing.T) {
	in := voice.Interpretation{
		Kind:        voice.KindInspect,
		HiveNumber:  ptr(" 12 "),
		QueenState:  ptr("dancing"),
		BeeFrames:   ptr(7),
		BroodFrames: ptr(99),
		Temperament: ptr("calm"),
		Actions:     []string{"super_added", "super_added", "painted"},
		Amount:      ptr(3.0),
		TaskTitle:   ptr("not a task"),
	}
	out := in.Normalized()
	if *out.HiveNumber != "12" || out.QueenState != nil || *out.BeeFrames != 7 || out.BroodFrames != nil ||
		*out.Temperament != "calm" || !slices.Equal(out.Actions, []string{"super_added"}) ||
		out.Amount != nil || out.TaskTitle != nil {
		t.Errorf("normalized %+v", out)
	}

	task := voice.Interpretation{Kind: voice.KindTask, TaskTitle: ptr("Şurup ver"), TaskDay: ptr("cuma")}.Normalized()
	if *task.TaskTitle != "Şurup ver" || task.TaskDay != nil {
		t.Errorf("task %+v", task)
	}
	treat := voice.Interpretation{Kind: voice.KindTreat, HiveNumber: ptr("4"), WholeApiary: true, Amount: ptr(2.0)}.Normalized()
	if *treat.HiveNumber != "4" || !treat.WholeApiary || treat.Amount != nil {
		t.Errorf("treat %+v", treat)
	}
	harvest := voice.Interpretation{Kind: voice.KindHarvest, HiveNumber: ptr("4"), WholeApiary: true}.Normalized()
	if harvest.HiveNumber != nil || harvest.WholeApiary {
		t.Errorf("harvest %+v", harvest)
	}
	if k := (voice.Interpretation{Kind: "dance", HiveNumber: ptr("3")}).Normalized(); k.Kind != voice.KindUnknown || k.HiveNumber != nil {
		t.Errorf("unknown %+v", k)
	}
}

func TestSchemaCoversInterpretation(t *testing.T) {
	schema := voice.Schema()
	props := schema["properties"].(map[string]any)
	required := schema["required"].([]string)
	if !slices.IsSorted(required) || len(required) != len(props) {
		t.Errorf("required %v", required)
	}
	// Every JSON key of Interpretation is in the schema, and nothing more.
	raw, _ := json.Marshal(voice.Interpretation{})
	var keys map[string]any
	_ = json.Unmarshal(raw, &keys)
	if len(keys) != len(props) {
		t.Errorf("%d keys, %d schema properties", len(keys), len(props))
	}
	for k := range keys {
		if _, ok := props[k]; !ok {
			t.Errorf("schema lacks %s", k)
		}
	}
	if schema["additionalProperties"] != false {
		t.Error("additionalProperties must be false")
	}
}

func TestErrorsAreDistinct(t *testing.T) {
	if errors.Is(voice.ErrRefused, voice.ErrBadOutput) {
		t.Error("errors overlap")
	}
}
