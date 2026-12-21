package voice

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"slices"
	"strings"

	"github.com/anthropics/anthropic-sdk-go/v2"
	"github.com/anthropics/anthropic-sdk-go/v2/option"
)

// DefaultModel interprets when ANTHROPIC_VOICE_MODEL is unset.
const DefaultModel = "claude-opus-5-5"

var (
	// ErrRefused: the model declined the request.
	ErrRefused = errors.New("voice: model refused")
	// ErrBadOutput: the answer was not an Interpretation.
	ErrBadOutput = errors.New("voice: unusable model output")
)

// ClaudeInterpreter asks Claude, with structured output in the
// Interpretation schema. Effort is low: the task is short extraction.
type ClaudeInterpreter struct {
	client anthropic.Client
	model  string
}

// NewClaudeInterpreter uses apiKey; model empty means DefaultModel.
func NewClaudeInterpreter(apiKey, model string) *ClaudeInterpreter {
	if strings.TrimSpace(model) == "" {
		model = DefaultModel
	}
	return &ClaudeInterpreter{
		client: anthropic.NewClient(option.WithAPIKey(apiKey)),
		model:  model,
	}
}

// Interpret implements Interpreter.
func (c *ClaudeInterpreter) Interpret(ctx context.Context, req Request) (Interpretation, error) {
	resp, err := c.client.Beta.Messages.New(ctx, anthropic.BetaMessageNewParams{
		Model:     anthropic.Model(c.model),
		MaxTokens: 4000,
		System:    []anthropic.BetaTextBlockParam{{Text: systemPrompt}},
		Messages: []anthropic.BetaMessageParam{
			anthropic.NewBetaUserMessage(anthropic.NewBetaTextBlock(userPrompt(req))),
		},
		OutputConfig: anthropic.BetaOutputConfigParam{
			Effort: anthropic.BetaOutputConfigEffortLow,
			Format: anthropic.BetaJSONOutputFormatParam{Schema: Schema()},
		},
		// A declined request is re-served by a fallback model in the same
		// call instead of failing.
		Betas:     []anthropic.AnthropicBeta{anthropic.AnthropicBetaServerSideFallback2026_07_01},
		Fallbacks: anthropic.BetaFallbacksParamOfDefault(),
	})
	if err != nil {
		return Interpretation{}, err
	}
	if resp.StopReason == anthropic.BetaStopReasonRefusal {
		return Interpretation{}, ErrRefused
	}
	var text strings.Builder
	for _, block := range resp.Content {
		if b, ok := block.AsAny().(anthropic.BetaTextBlock); ok {
			text.WriteString(b.Text)
		}
	}
	var out Interpretation
	if err := json.Unmarshal([]byte(text.String()), &out); err != nil {
		return Interpretation{}, fmt.Errorf("%w: %v", ErrBadOutput, err)
	}
	return out, nil
}

func userPrompt(req Request) string {
	return fmt.Sprintf("Language: %s\nToday: %s\nSentence: %s",
		req.Language, req.Today, req.Text)
}

const systemPrompt = `You turn one sentence a beekeeper said to a field app into a command. The app opens a form with it; the beekeeper checks and saves, so leave a field null rather than guess.

Kinds:
- inspect: what was seen in one hive (queen, eggs, frame counts, temperament, swarm signs, queen cells, disease) and what was done (super added/removed, frames or foundation added, fed, queen excluder, entrance reduced, pollen trap). "save" true only if they said to save or move to the next hive.
- feed: syrup, cake or pollen substitute given to a hive or the whole apiary. amount is per hive, in liters for syrup and kilograms otherwise. syrup_1_1 is thin/stimulative, syrup_2_1 thick/winter; syrup with no ratio: feeding_kind null.
- add_hive: a new hive; hive_number is its number.
- task: a reminder or to-do. task_title is a short imperative title in the sentence's language, first letter capital, without the date words. task_day is the due day computed from Today (tomorrow, in 3 days, Friday = the next Friday), null if none.
- treat: a varroa or disease treatment (oxalic acid, amitraz strips) given to a hive or, with whole_apiary, the whole apiary. The app asks the drug in the form.
- varroa: a mite count or test (sugar roll, alcohol wash) on a hive.
- queen: a new queen given to a hive or the queen replaced.
- harvest: honey harvested or extracted in the apiary; no hive_number.
- last_inspection: a question about when a hive was last inspected.
- today: a question about what there is to do today.
- unknown: anything else.

hive_number is the hive's number or label as said ("12", "A3"), digits for spoken numbers, null if none. queen_state: seen if the queen was seen, eggs if only eggs/young brood, none if queenless or neither. queen_cells: the kind if said, none if they said there are none, null if cells were mentioned without a kind. Turkish field words: ana/ana arı = queen, yumurta = eggs, arılı = frames of bees, yavrulu/kurtlu = brood frames, ballı/sırlı = honey frames, ballık/bal katı = super, meme/yüksük = queen cells, oğul = swarm, sakin = calm, sinirli/hırçın = nervous, kireç/çürüklük/nosema = disease, şurup/şeker suyu = syrup, kek/fondan/şeker hamuru = cake.`

// Schema is the JSON schema of Interpretation: every key required, a field
// that was not said is null.
func Schema() map[string]any {
	nullable := func(t map[string]any) map[string]any {
		return map[string]any{"anyOf": []any{t, map[string]any{"type": "null"}}}
	}
	str := map[string]any{"type": "string"}
	enum := func(values []string) map[string]any {
		return nullable(map[string]any{"type": "string", "enum": values})
	}
	integer := nullable(map[string]any{"type": "integer"})
	boolean := nullable(map[string]any{"type": "boolean"})
	props := map[string]any{
		"kind":              map[string]any{"type": "string", "enum": Kinds},
		"hive_number":       nullable(str),
		"queen_state":       enum(QueenStates),
		"bee_frames":        integer,
		"brood_frames":      integer,
		"honey_frames":      integer,
		"temperament":       enum(Temperament),
		"swarm_signs":       boolean,
		"queen_cells":       enum(QueenCells),
		"disease_suspected": boolean,
		"actions": map[string]any{
			"type":  "array",
			"items": map[string]any{"type": "string", "enum": Actions},
		},
		"save":         map[string]any{"type": "boolean"},
		"feeding_kind": enum(FeedingKinds),
		"amount":       nullable(map[string]any{"type": "number"}),
		"whole_apiary": map[string]any{"type": "boolean"},
		"task_title":   nullable(str),
		"task_day":     nullable(str),
	}
	required := make([]string, 0, len(props))
	for k := range props {
		required = append(required, k)
	}
	// Fixed order: the schema is the same bytes on every call.
	slices.Sort(required)
	return map[string]any{
		"type":                 "object",
		"properties":           props,
		"required":             required,
		"additionalProperties": false,
	}
}
