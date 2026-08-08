{
  description = "NBA analytics dbt project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
          };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              python313
              python313Packages.pip
              python313Packages.virtualenv

              duckdb

              git
              gh
            ];

            shellHook = ''
              export NBA_DB_PATH="$PWD/data/nba.duckdb"
              export VENV_DIR="$PWD/.venv"

              mkdir -p "$PWD/data"

              if [ ! -d "$VENV_DIR" ]; then
                echo "Creating Python environment..."
                python -m venv "$VENV_DIR"
              fi

              source "$VENV_DIR/bin/activate"

              if ! python -c "import dbt.adapters.duckdb" 2>/dev/null; then
                echo "Installing dbt-duckdb..."
                pip install --upgrade pip
                pip install dbt-duckdb
              fi

              echo ""
              echo "NBA development environment"
              echo "Python:  $(python --version)"
              echo "DuckDB: $(duckdb --version)"
              echo "dbt:     $(dbt --version | head -1)"
            '';
          };
        });
    };
}
