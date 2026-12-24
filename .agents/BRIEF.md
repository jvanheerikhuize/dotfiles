# Brief: dotfiles

Stage 2 of the three-stage machine rebuild: turns a clean Ubuntu install into the dev workstation (`dev`) or a
headless host (`server`) from declarative YAML profiles. Idempotent; stage 1 is Autoinstall-YAML, stage 3 agentic-workspace.

## Map
```text
dotfiles/
├── install.sh            entry point: --profile, --dry-run, --validate-only, --non-interactive
├── profiles/             base.yaml -> desktop.yaml -> dev.yaml; server.yaml extends base
├── dotfiles/             .bashrc, .bash_aliases, .bash_profile, .gitconfig, .config/ (symlinked into $HOME)
├── gnome/dconf.ini       dock, tiling, theme; loaded for desktop profiles
├── src/                  packages.sh, dotfiles.sh, validate.sh, setup-git-identity.sh, setup-ssh.sh, utils.sh
└── docs/TRIAGE.md        what the reference machine has and where each item now lives
```

## Check
`shellcheck install.sh src/*.sh tests/*.sh && tests/test-git-identity.sh && ./install.sh --profile dev --validate-only && ./install.sh --profile server --validate-only`

## Do not edit
1. Nothing is generated. The README's verification record changes only after a real VM run.

## Rules
1. Declarative only: a package goes in a profile, not in a script.
2. No secrets: git identity and SSH keys are set per machine by the `src/setup-*.sh` scripts.
3. GUI apps are Flatpak first; the shell is plain bash. What must exist before first login belongs to stage 1.
