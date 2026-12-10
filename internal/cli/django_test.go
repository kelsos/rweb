package cli

import (
	"testing"

	"github.com/kelsos/rweb/internal/config"
)

func TestApplyDjangoServer(t *testing.T) {
	cfg := config.Default()
	if err := applyDjangoServer(cfg, ""); err != nil || cfg.Django.Server != config.DjangoRunserver {
		t.Fatalf("empty override changed the server: %q, %v", cfg.Django.Server, err)
	}
	if err := applyDjangoServer(cfg, "gunicorn"); err != nil || cfg.Django.Server != config.DjangoGunicorn {
		t.Fatalf("gunicorn override not applied: %q, %v", cfg.Django.Server, err)
	}
	if err := applyDjangoServer(cfg, "uwsgi"); err == nil {
		t.Fatal("unknown server accepted")
	}
}
