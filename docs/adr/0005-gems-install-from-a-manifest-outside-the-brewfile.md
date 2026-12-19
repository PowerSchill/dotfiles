# Gems install from a manifest, outside the Brewfile

`brew bundle` has no `gem` entry type, so Ruby gems cannot go in the Brewfile that ADR 0004 makes the
primary Package installer. Gems are declared in `packages.homebrew.gems`, bucketed by Role like casks, and
rendered to `~/.config/dotfiles/gems.txt` (one `name [requirement]` per line). A `run_onchange_after_`
script reads that manifest and runs `gem install` with Homebrew's `ruby`, which is in the `dev` bucket.

The system Ruby is not used: it is Apple's, it wants sudo, and an OS update can replace it. A gem entry
takes `name`, `version`, `platforms` and `excludeEphemeral`. It takes no `options`, `when` or `source`, so a
gem always comes from rubygems.org.

## Considered Options

- **A `~/.Gemfile` and `bundle install`**: rejected. Bundler resolves one dependency set, but these are
  stand-alone tools that should not constrain each other.
- **A Brewfile `system` or `postinstall` hook per gem**: rejected. It hides the install from the script
  that can report failures, and `brew bundle check` would not know about it.

## Consequences

- Apply installs missing gems and never uninstalls. `packages:check` and `packages:leftovers` read the
  manifest; `packages:cleanup` and `packages:audit` ignore gems.
- A Ruby minor upgrade starts a new gem directory. Re-run with `chezmoi apply --force`; gems already
  present are skipped.
- A Machine without Homebrew's `ruby` warns and skips the gems; it does not fail Apply.
