{
  description = "Touying + ox-typst presentation tutorial — self-contained Emacs + Typst";

  # Prerequisites for students (one-time, ~2 min on Debian):
  #
  #   1. Install Nix (multi-user):
  #        sh <(curl -L https://nixos.org/nix/install) --daemon
  #      Then open a new shell.
  #
  #   2. Enter this directory and run:
  #        nix --extra-experimental-features 'nix-command flakes' develop
  #      (or enable flakes permanently by adding
  #         experimental-features = nix-command flakes
  #       to ~/.config/nix/nix.conf, then just `nix develop`.)
  #
  # The first run downloads Emacs + Typst + fonts from the Nix cache (~500MB).
  # Subsequent runs are instant. flake.lock pins exact versions for everyone.

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # Bundle the fonts Touying's themes expect. Without this, a stock
        # Debian box would render the slides with a fallback font because
        # the Nix-built typst does not see system fonts.
        fonts = pkgs.symlinkJoin {
          name = "typst-fonts";
          paths = with pkgs; [
            fira          # Fira Sans — used by metropolis theme
            fira-code     # monospace for code blocks
            dejavu_fonts  # universal fallback
            liberation_ttf
            inter
          ];
        };

        # typst wrapper that always sees the bundled fonts.
        # Note: typst 0.14 rejects empty path entries, so only append a
        # separator + existing value when one is actually set.
        typst = pkgs.writeShellScriptBin "typst" ''
          if [ -n "''${TYPST_FONT_PATHS:-}" ]; then
            export TYPST_FONT_PATHS="${fonts}/share/fonts:$TYPST_FONT_PATHS"
          else
            export TYPST_FONT_PATHS="${fonts}/share/fonts"
          fi
          exec ${pkgs.typst}/bin/typst "$@"
        '';

        # Emacs bundle used by `clean-emacs`. We only ship what init.el
        # actually requires — clean-emacs runs -Q so the user's personal
        # packages are never loaded.
        emacsWithPkgs = (pkgs.emacsPackagesFor pkgs.emacs).emacsWithPackages
          (epkgs: with epkgs; [
            org
            ox-typst
            pdf-tools           # PDF viewer (poppler) — bundles epdfinfo
            typst-ts-mode       # major mode for .typ files (tree-sitter)
            (treesit-grammars.with-grammars (g: [
              g.tree-sitter-typst
            ]))
          ]);

        # The init.el lives next to demo-ppt.org so students can read/edit
        # it. We bake a copy into the Nix store as a fallback for when
        # clean-emacs is run from a directory that does not have one.
        bakedInit = pkgs.writeText "init.el" (builtins.readFile ./init.el);

        cleanEmacs = pkgs.writeShellScriptBin "clean-emacs" ''
          # Make sure the wrapped typst (with fonts) is on PATH for ox-typst.
          export PATH="${typst}/bin:$PATH"
          if [ -n "''${TYPST_FONT_PATHS:-}" ]; then
            export TYPST_FONT_PATHS="${fonts}/share/fonts:$TYPST_FONT_PATHS"
          else
            export TYPST_FONT_PATHS="${fonts}/share/fonts"
          fi
          # Prefer the live init.el in the current directory so edits take
          # effect on next launch; fall back to the baked-in copy otherwise.
          if [ -f "$PWD/init.el" ]; then
            INIT="$PWD/init.el"
          else
            INIT="${bakedInit}"
          fi
          exec ${emacsWithPkgs}/bin/emacs -Q -l "$INIT" "$@"
        '';

        # One-shot compile of the demo, useful as a smoke test.
        # Runs in the user's current working directory.
        compileDemo = pkgs.writeShellScriptBin "compile-demo" ''
          set -e
          if [ ! -f demo-ppt.typ ]; then
            echo "compile-demo: demo-ppt.typ not found in $PWD" >&2
            echo "  cd into the directory that contains demo-ppt.typ first." >&2
            exit 1
          fi
          ${typst}/bin/typst compile demo-ppt.typ
          echo "→ $PWD/demo-ppt.pdf"
        '';
      in {
        devShells.default = pkgs.mkShell {
          # We deliberately do NOT expose the bundled `emacs` on PATH —
          # only `clean-emacs`. A personal Emacs config running against
          # this minimal bundle would fail to load its usual packages,
          # which is confusing. Students get a clean, predictable Emacs;
          # power users keep using their own `emacs` outside the shell.
          packages = [
            typst
            pkgs.tinymist       # Typst LSP — autocomplete, errors, hover docs
            pkgs.typstyle       # Typst formatter (used by tinymist)
            cleanEmacs
            compileDemo
          ];

          # Belt-and-suspenders: even if typst is invoked outside the
          # wrapper, the env still points at the bundled fonts.
          TYPST_FONT_PATHS = "${fonts}/share/fonts";

          shellHook = ''
            cat <<'EOF'
            ── Touying + ox-typst dev shell ─────────────────────────────
            Tools available:
              typst         — Typst compiler (with bundled fonts)
              tinymist      — Typst LSP server (autocompletion, errors)
              typstyle      — Typst formatter
              clean-emacs   — Emacs -Q with init.el (org + ox-typst +
                              pdf-tools + typst-ts-mode + eglot)
              compile-demo  — typst compile demo-ppt.typ

            Quick test:
              compile-demo                 # produces demo-ppt.pdf
              clean-emacs demo-ppt.org     # then C-c C-e y o
              clean-emacs demo-ppt.typ     # eglot connects to tinymist
            ─────────────────────────────────────────────────────────────
            EOF
            echo "  typst       : $(${typst}/bin/typst --version)"
            echo "  clean-emacs : $(${emacsWithPkgs}/bin/emacs --version | head -n1)"
            echo
          '';
        };

        packages = {
          default = cleanEmacs;
          inherit cleanEmacs compileDemo;
          typst = typst;
        };

        apps.default = {
          type = "app";
          program = "${cleanEmacs}/bin/clean-emacs";
        };
      });
}
