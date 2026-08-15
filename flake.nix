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
              uv

              duckdb

              git
              gh
            ];

            shellHook = ''
              export NBA_DB_PATH="$PWD/data/nba.duckdb"
              export UV_PROJECT_ENVIRONMENT="$PWD/.venv"

              mkdir -p "$PWD/data"

              nix_python="$(command -v python)"
              uv sync --frozen --python "$nix_python"
              source "$UV_PROJECT_ENVIRONMENT/bin/activate"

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
