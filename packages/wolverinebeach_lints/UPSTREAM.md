# wolverinebeach_lints 0.1.0

- Published source: https://github.com/tjarvstrand/wolverinebeach_dart_util.git
  (`packages/wolverinebeach_lints`), commit `5f9ca5beb4310f507e5dab83194e35e0cd55cab1`.
- Vendored because the upstream Git dependency is SSH-only
  (`git@github.com:tjarvstrand/wolverinebeach_dart_util.git`), which fails for
  anyone without a GitHub SSH key and for environments that cannot reach
  github.com.

The package is not published on pub.dev, so it stays a local path dependency.
Only `lib/*.yaml` is kept; the upstream monorepo root, workspace file and
`resolution: workspace` marker are dropped so the package resolves standalone.
