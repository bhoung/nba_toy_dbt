# Nix + direnv setup

## Install Nix

```bash
bash <(curl -L https://nixos.org/nix/install) --daemon
```

Restart the terminal after installation, then:

```bash
nix --version
```

## Enable flakes

```bash
mkdir -p ~/.config/nix

echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

## Install direnv and nix-direnv

```bash
nix profile install nixpkgs#direnv nixpkgs#nix-direnv
```

Configure bash:

```bash
echo 'eval "$(direnv hook bash)"' >> ~/.bashrc
source ~/.bashrc
```

Configure nix-direnv:

```bash
mkdir -p ~/.config/direnv

cat > ~/.config/direnv/direnvrc <<'EOF'
source $HOME/.nix-profile/share/nix-direnv/direnvrc
EOF
```

## Project setup

Architecture targets:

```text
M1 Mac:        aarch64-darwin
GitHub Actions: x86_64-linux
```

From the project root:

```bash
echo 'use flake' > .envrc
direnv allow
```

Check the environment:

```bash
which python
which dbt
which duckdb

python --version
dbt --version
duckdb --version
```

The first activation creates `.venv` from the committed `uv.lock`. Later
activations reconcile the environment to that same lock. They do not resolve
new package versions.

When intentionally changing Python dependencies, edit `pyproject.toml` and
regenerate the lock inside the Nix environment:

```bash
nix develop --command uv lock
```

Commit `pyproject.toml` and `uv.lock` together. To reproduce the environment
without direnv, run:

```bash
nix develop --command uv sync --frozen
```


```bash
mkdir -p models/{staging,intermediate,marts} ingestion seeds snapshots data
```


```
dbt debug --profiles-dir .
```
