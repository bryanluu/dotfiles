# Shared by the commit hook and the pull request check. Source it, don't run it.
title_limit=50

# Characters, not bytes, whatever the language settings: skips the later bytes of each one
title_length() { printf %s "$1" | LC_ALL=C tr -d '\200-\277' | wc -c | tr -d ' '; }
