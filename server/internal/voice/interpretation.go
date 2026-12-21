package voice

import (
	"slices"
	"strings"
	"time"
)

// Kind is the command; the app's VoiceCommand classes.
const (
	KindInspect = "inspect"
	KindFeed    = "feed"
	KindAddHive = "add_hive"
	KindTask    = "task"
	// Forms opened with only the hive (the harvest with the apiary).
	KindTreat   = "treat"
	KindVarroa  = "varroa"
	KindQueen   = "queen"
	KindHarvest = "harvest"
	// Questions the app answers from its own records.
	KindLastInspection = "last_inspection"
	KindToday          = "today"
	KindUnknown        = "unknown"
)

// Allowed values; the same strings as the app's server enums
// (QueenState, Temperament, QueenCells, InspectionAction, FeedingKind).
var (
	Kinds = []string{
		KindInspect, KindFeed, KindAddHive, KindTask, KindTreat, KindVarroa,
		KindQueen, KindHarvest, KindLastInspection, KindToday, KindUnknown,
	}
	QueenStates = []string{"seen", "eggs", "none"}
	Temperament = []string{"calm", "nervous"}
	QueenCells  = []string{"none", "swarm", "supersedure", "emergency"}
	Actions     = []string{
		"super_added", "super_removed", "frames_added", "foundation_added",
		"fed", "excluder_fitted", "entrance_reduced", "pollen_trap_fitted",
	}
	FeedingKinds = []string{"syrup_1_1", "syrup_2_1", "bee_cake", "pollen_substitute"}
)

// MaxFrames is the most frames a field takes (the app's
// maxInspectionFrames).
const MaxFrames = 30

// Interpretation is a command as the model gives it; every field the
// sentence did not say is nil. It is also the route's answer.
type Interpretation struct {
	Kind       string  `json:"kind"`
	HiveNumber *string `json:"hive_number"`

	QueenState       *string  `json:"queen_state"`
	BeeFrames        *int     `json:"bee_frames"`
	BroodFrames      *int     `json:"brood_frames"`
	HoneyFrames      *int     `json:"honey_frames"`
	Temperament      *string  `json:"temperament"`
	SwarmSigns       *bool    `json:"swarm_signs"`
	QueenCells       *string  `json:"queen_cells"`
	DiseaseSuspected *bool    `json:"disease_suspected"`
	Actions          []string `json:"actions"`
	Save             bool     `json:"save"`

	FeedingKind *string  `json:"feeding_kind"`
	Amount      *float64 `json:"amount"`
	WholeApiary bool     `json:"whole_apiary"`

	TaskTitle *string `json:"task_title"`
	// TaskDay is "YYYY-MM-DD".
	TaskDay *string `json:"task_day"`
}

// Normalized drops what the app could not use: unknown enum values,
// frame counts out of range, a non-positive amount, a malformed day and
// fields that do not belong to the kind. An unknown kind becomes
// KindUnknown with nothing else.
func (i Interpretation) Normalized() Interpretation {
	if !slices.Contains(Kinds, i.Kind) || i.Kind == KindUnknown {
		return Interpretation{Kind: KindUnknown, Actions: []string{}}
	}
	out := Interpretation{Kind: i.Kind, Actions: []string{}}
	if n := trimmed(i.HiveNumber); n != nil && len(*n) <= 20 &&
		i.Kind != KindHarvest && i.Kind != KindToday {
		out.HiveNumber = n
	}
	switch i.Kind {
	case KindInspect:
		out.QueenState = oneOf(i.QueenState, QueenStates)
		out.BeeFrames = frames(i.BeeFrames)
		out.BroodFrames = frames(i.BroodFrames)
		out.HoneyFrames = frames(i.HoneyFrames)
		out.Temperament = oneOf(i.Temperament, Temperament)
		out.SwarmSigns = i.SwarmSigns
		out.QueenCells = oneOf(i.QueenCells, QueenCells)
		out.DiseaseSuspected = i.DiseaseSuspected
		for _, a := range i.Actions {
			if slices.Contains(Actions, a) && !slices.Contains(out.Actions, a) {
				out.Actions = append(out.Actions, a)
			}
		}
		out.Save = i.Save
	case KindFeed:
		out.FeedingKind = oneOf(i.FeedingKind, FeedingKinds)
		if i.Amount != nil && *i.Amount > 0 && *i.Amount <= 1000 {
			out.Amount = i.Amount
		}
		out.WholeApiary = i.WholeApiary
	case KindTreat:
		out.WholeApiary = i.WholeApiary
	case KindTask:
		if t := trimmed(i.TaskTitle); t != nil && len(*t) <= 200 {
			out.TaskTitle = t
		}
		if d := trimmed(i.TaskDay); d != nil {
			if _, err := time.Parse(time.DateOnly, *d); err == nil {
				out.TaskDay = d
			}
		}
	}
	return out
}

func trimmed(s *string) *string {
	if s == nil {
		return nil
	}
	t := strings.TrimSpace(*s)
	if t == "" {
		return nil
	}
	return &t
}

func oneOf(s *string, allowed []string) *string {
	if s == nil || !slices.Contains(allowed, *s) {
		return nil
	}
	return s
}

func frames(n *int) *int {
	if n == nil || *n < 0 || *n > MaxFrames {
		return nil
	}
	return n
}
