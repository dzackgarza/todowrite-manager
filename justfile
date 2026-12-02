set fallback := true
repo_root := justfile_directory()
python_qc_justfile := "/home/dzack/ai/quality-control/justfile"

[private]
default:
    @just test

[private]
install:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{repo_root}}"
    exec uv sync --dev

[private]
_format:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{repo_root}}"
    exec uv run ruff format .

[private]
_lint:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{repo_root}}"
    exec uv run ruff check .

[private]
_typecheck:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{repo_root}}"
    exec uv run basedpyright

[private]
_quality-control:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{repo_root}}"
    exec uv run pytest tests

[private]
test: _lint _typecheck _quality-control

[private]
check: test

[doc("Run one test file or an exact case in that file.")]
test-file file case="":
    @ai-test-focus --runner pytest --file {{quote(file)}} {{if case == "" { "" } else { "--case " + quote(case) }}}

[private]
test-commit:
    @ai-review-ci local-check --scope staged

[private]
test-push:
    @ai-review-ci local-check --scope push
