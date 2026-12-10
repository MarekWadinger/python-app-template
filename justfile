# Task runner for python-project-template
# Requires `just` (https://github.com/casey/just) and `uv`

# Use bash for interactive prompts and bashisms
set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

# List the recipes, grouped
default:
    @just --list

alias help := default

# >>> TEMPLATE INIT >>>
# This whole block is removed automatically after init runs (from just or make).

# Initialize a new project from this template (asks for its name, author and GitHub user)
[group('setup')]
init:
    @echo "🚀 Initializing Python project from template..."
    @echo ""
    @read -p "Project name (snake_case): " PROJECT_NAME; \
    if [[ -z "$PROJECT_NAME" ]]; then \
        echo -e "\033[1;31m\033[1merror\033[0m\033[1m:\033[0m \033[1mProject name cannot be empty.\033[0m"; \
        exit 1; \
    fi; \
    read -p "Project description (default: none): " PROJECT_DESC; \
    read -p "Python version (default: 3.15): " PYTHON_VER; \
    PYTHON_VER=${PYTHON_VER:-3.15}; \
    if [[ "`printf '%s\n' 3.15 "$PYTHON_VER" | sort -V | head -n1`" != "3.15" ]]; then \
        echo -e "\033[1;31m\033[1merror\033[0m\033[1m:\033[0m \033[1mPython version must be 3.15 or newer.\033[0m"; \
        exit 1; \
    fi; \
    read -p "Author name (default: none): " AUTHOR_NAME; \
    read -p "Author email (default: none): " AUTHOR_EMAIL; \
    read -p "GitHub username: " GITHUB_USER; \
    if [[ -z "$GITHUB_USER" ]]; then \
        echo -e "\033[1;31m\033[1merror\033[0m\033[1m:\033[0m \033[1mGitHub username cannot be empty.\033[0m"; \
        exit 1; \
    fi; \
    read -p "Set up Codecov coverage upload? (Y/n): " CODECOV; \
    echo ""; \
    echo "📝 Updating project files..."; \
    PROJECT_MODULE=`echo "$PROJECT_NAME" | tr '-' '_'`; \
    for file in pyproject.toml README.md src/python_app_template/__init__.py src/python_app_template/main.py tests/__init__.py tests/test_python_app_template.py .github/workflows/*.yml .github/ISSUE_TEMPLATE/*.md .github/pull_request_template.md; do \
        if [ -f "$file" ]; then \
            echo "Updating $file..."; \
            sed -i.bak "s|python-project-template|$PROJECT_NAME|g" "$file"; \
            sed -i.bak "s|Your Name|$AUTHOR_NAME|g" "$file"; \
            sed -i.bak "s|your.email@example.com|$AUTHOR_EMAIL|g" "$file"; \
            sed -i.bak "s|yourusername|$GITHUB_USER|g" "$file"; \
            sed -i.bak "s|A comprehensive Python project template with pre-commit, CI/CD, and automated setup|$PROJECT_DESC|g" "$file"; \
            sed -i.bak "s|python_app_template|$PROJECT_MODULE|g" "$file"; \
            rm "$file.bak"; \
        fi; \
    done; \
    echo "$PYTHON_VER" > .python-version; \
    echo "🔗 Pointing project URLs at github.com/$GITHUB_USER/$PROJECT_NAME..."; \
    sed -i.bak "s|MarekWadinger/python-app-template|$GITHUB_USER/$PROJECT_NAME|g" pyproject.toml; \
    rm pyproject.toml.bak; \
    echo "📝 Resetting version and changelog..."; \
    sed -i.bak 's|^version = ".*"|version = "0.1.0"|' pyproject.toml; \
    rm pyproject.toml.bak; \
    sed -i.bak 's|^__version__ = ".*"|__version__ = "0.1.0"|' src/python_app_template/__init__.py; \
    rm src/python_app_template/__init__.py.bak; \
    printf '# Changelog\n\nThis changelog is maintained automatically by [commitizen](https://commitizen-tools.github.io/commitizen/) on version bumps.\n' > CHANGELOG.md; \
    for rule in python python-tests; do \
        if [ -e "$HOME/.claude/rules/$rule.md" ]; then \
            echo "📏 Using the global ~/.claude/rules/$rule.md; removing the repo's copy..."; \
            rm -f ".claude/rules/$rule.md"; \
            sed -i.bak "/\.claude\/rules\/$rule\.md/d" README.md; \
            rm README.md.bak; \
        fi; \
    done; \
    rmdir .claude/rules .claude 2>/dev/null || true; \
    echo "📝 Cleaning up README.md..."; \
    sed -i.bak '/<!-- TEMPLATE_USAGE_START -->/,/<!-- TEMPLATE_USAGE_END -->/d' README.md; \
    sed -i.bak 's/<!-- PROJECT_README_START -->//g' README.md; \
    sed -i.bak 's/<!-- PROJECT_README_END -->//g' README.md; \
    rm README.md.bak; \
    cat -s README.md > README.md.tmp && mv README.md.tmp README.md; \
    rm -f TEMPLATE_USAGE.md; \
    if [[ "$CODECOV" =~ ^[Nn] ]]; then \
        echo "📊 Removing Codecov integration..."; \
        sed -i.bak '/- name: Upload coverage to Codecov/,/fail_ci_if_error: false/d' .github/workflows/ci.yml; \
        rm -f .github/workflows/ci.yml.bak; \
        sed -i.bak '/codecov\.io/d' README.md; \
        rm -f README.md.bak; \
    fi; \
    if [ "$PROJECT_MODULE" != "python_app_template" ]; then \
        echo "📁 Renaming module directories..."; \
        mv src/python_app_template src/$PROJECT_MODULE; \
        mv tests/test_python_app_template.py tests/test_$PROJECT_MODULE.py; \
    fi; \
    echo "🔒 Regenerating lockfile for the renamed project..."; \
    uv lock; \
    echo ""; \
    echo "🧰 Selecting task runner..."; \
    if command -v just >/dev/null 2>&1; then \
        echo "'just' is available — keeping justfile, removing Makefile."; \
        rm -f Makefile; \
        sed -i.bak '/^# >>> TEMPLATE INIT >>>/,/^# <<< TEMPLATE INIT <<</d' justfile; \
        rm -f justfile.bak; \
        echo ""; \
        echo "✅ Project initialized successfully!"; \
        echo ""; \
        echo "Next steps:"; \
        echo "1. just dev-install"; \
        echo "2. just install-hooks"; \
        echo "3. Start coding!"; \
    else \
        echo "'just' not found — keeping Makefile, removing justfile."; \
        rm -f justfile; \
        sed -i.bak '/^# >>> TEMPLATE INIT >>>/,/^# <<< TEMPLATE INIT <<</d' Makefile; \
        rm -f Makefile.bak; \
        sed -i.bak -e 's|just dev-install|make install|g' -e 's|just install-hooks|make install|g' -e 's|just check|make validate|g' -e 's|just |make |g' README.md; \
        rm -f README.md.bak; \
        sed -i.bak -e '/- name: Install just/,+1d' -e 's|run: just |run: make |g' .github/workflows/ci.yml; \
        rm -f .github/workflows/ci.yml.bak; \
        echo ""; \
        echo "✅ Project initialized successfully!"; \
        echo ""; \
        echo "Next steps:"; \
        echo "1. make install"; \
        echo "2. Start coding!"; \
    fi; \
    if [[ ! "$CODECOV" =~ ^[Nn] ]]; then \
        echo ""; \
        echo "📊 Codecov: enable this repo at https://app.codecov.io and add the"; \
        echo "   CODECOV_TOKEN repository secret so coverage uploads work."; \
    fi
    git add .
    git commit -m 'chore: initialize project from template'

# <<< TEMPLATE INIT <<<

# Install the project's dependencies
[group('setup')]
install:
    @echo "📦 Installing project dependencies..."
    uv sync

# Install the development dependencies (every dependency group)
[group('setup')]
dev-install:
    @echo "🛠️  Installing development dependencies..."
    uv sync

# Install the pre-commit, commit-msg and pre-push hooks
[group('setup')]
install-hooks:
    @echo "🪝 Installing pre-commit hooks..."
    uv run pre-commit install

# New branch from origin/main in its own worktree (../<repo>.worktrees/<name>), for parallel sessions
[group('dev')]
worktree name:
    @echo "🌳 Creating worktree for branch {{ name }}..."
    git fetch -q origin
    root="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"; \
    dir="$root.worktrees/{{ replace(name, '/', '-') }}"; \
    git worktree add -b {{ name }} "$dir" origin/main && cd "$dir" && uv sync && \
    echo "Ready: cd $dir   (remove later: git worktree remove <path>)"

# Run the tests
[group('quality')]
test:
    @echo "🧪 Running tests..."
    uv run pytest

# Run the tests with a coverage report (terminal, HTML and XML)
[group('quality')]
test-cov:
    @echo "🧪 Running tests with coverage..."
    uv run pytest --cov=src --cov-report=term --cov-report=html --cov-report=xml

# Check lint, formatting and declared dependencies (ruff, deptry); changes nothing
[group('quality')]
lint:
    @echo "🔍 Running linting..."
    uv run ruff check .
    uv run ruff format --check .
    uv run deptry .

# Type-check with ty
[group('quality')]
typecheck:
    @echo "🔎 Running type checks..."
    uv run ty check .

# Format the code and apply ruff's safe fixes
[group('dev')]
format:
    @echo "🎨 Formatting code..."
    uv run ruff format .
    uv run ruff check --fix .

# Audit dependencies for known vulnerabilities (code security is ruff's S rules)
[group('quality')]
security:
    @echo "🔒 Running security checks..."
    uv run pip-audit --skip-editable

alias validate := check

# Run every check: lint, typecheck, tests with coverage, security
[group('quality')]
check:
    @echo "✅ Running all checks..."
    just lint
    just typecheck
    just test-cov
    just security

# Remove build artifacts and caches
[group('build')]
clean:
    @echo "🧹 Cleaning build artifacts..."
    rm -rf build/
    rm -rf dist/
    rm -rf *.egg-info/
    rm -rf .coverage
    rm -rf htmlcov/
    rm -rf .pytest_cache/
    rm -rf .mypy_cache/
    rm -rf .ruff_cache/
    rm -f coverage.xml
    find . -type d -name __pycache__ -delete
    find . -type f -name "*.pyc" -delete

# Build the sdist and wheel into dist/
[group('build')]
build:
    @echo "🏗️  Building package..."
    uv build

# Bump the version, update CHANGELOG.md and tag locally (CI does this on every merge to main)
[group('release')]
bump:
    @echo "🔼 Bumping version..."
    uv run cz bump

# Preview the changelog for the next version (dry run)
[group('release')]
changelog:
    @echo "📜 Generating changelog (dry run)..."
    uv run cz changelog --dry-run

# One-time, after creating the repo: release deploy key, secret and the main ruleset (needs repo admin)
[group('release')]
release-setup:
    @echo "🔑 Setting up automatic releases..."
    scripts/release-setup.sh
