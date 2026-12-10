package cli

import (
	"fmt"

	"github.com/kelsos/rweb/internal/config"
)

// djangoServerOverride is the global --django-server flag: it picks how the
// django service serves the app for this run, over [django] server.
var djangoServerOverride string

// applyDjangoServer resolves --django-server into cfg in memory. It is never
// persisted, so `rweb restart django` needs the flag again to keep the mode.
func applyDjangoServer(cfg *config.Config, override string) error {
	if override == "" {
		return nil
	}
	if !config.ValidDjangoServer(override) {
		return fmt.Errorf("invalid --django-server %q (want %s or %s)",
			override, config.DjangoRunserver, config.DjangoGunicorn)
	}
	cfg.Django.Server = override
	return nil
}
