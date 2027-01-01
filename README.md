# Brindlewick YAML Lint

A Docker container action used in the GitHub Actions labs. It runs
[yamllint](https://github.com/adrienverge/yamllint) 1.38.0 inside `python:3.14-alpine`
and reports each problem as an annotation. Docker container actions run only on Linux runners.

```yaml
- uses: brindlewick-labs/lint-action@main
  with:
    path: .github/workflows
    strict: 'false'
```

Outputs: `warnings`, `errors`.
