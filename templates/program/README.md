# Program Module Template

Example for a new `programs.dev.foo` module (choose an unused directory):

```bash
mkdir -p modules/programs/dev
cp -r templates/program modules/programs/dev/foo
```

1. Replace `programs.category.program` with `programs.dev.foo` in **all retained Nix
   files**, including the `cfg` bindings.
2. Set a meaningful `mkEnableOption` description and replace `pkgs.program` with
   the actual package. Keep the Linux guard only for Linux-only programs.
3. Keep `default.nix`; remove `home.nix` if unused and add `system.nix` or
   `droid.nix` only when needed. Delete the copied `README.md`.
4. Enable the module in `hosts/<host>/modules.nix` or a profile, then follow the
   [module and validation guide](../../README.md#adding-a-program).
