# Copilot Instructions

## Project Snapshot
- Language: Ruby 3.3
- Main entry point: `lib/docx_replace.rb`
- Test stack: RSpec + SimpleCov
- Lint stack: RuboCop

## Development Rules
- Keep runtime dependencies in `docx_replace.gemspec`.
- Keep development and test dependencies in `Gemfile` groups.
- Maintain compatibility with Ruby `3.3.0`.
- Prefer small, readable methods and clear naming over compact code.

## Quality Gate
- Run `bundle exec rubocop` before opening a PR.
- Run `bundle exec rspec` before opening a PR.
- Keep line coverage at or above `90%`.

## CI Expectations
- `PR Linter` validates PR titles for Conventional Commits.
- `CI Pipeline` must pass (`rubocop` and `rspec`) for pushes and non-draft PRs to `master`.
- `Coverage Report` runs after successful CI for non-draft PRs and comments coverage in the PR.
- `Release` runs after successful CI on `master` pushes.
- `Publish` runs on published releases.
