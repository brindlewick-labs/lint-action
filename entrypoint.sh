#!/bin/sh
# lint-action: runs yamllint on a file or folder inside the container.
# Inputs arrive twice: as arguments ($1, $2, from runs.args in action.yml)
# and as INPUT_<NAME> environment variables set by the runner.

TARGET="${1:-}"
STRICT="${2:-false}"

echo "Arguments:   path='${TARGET}' strict='${STRICT}'"
echo "Environment: INPUT_PATH='${INPUT_PATH:-}' INPUT_STRICT='${INPUT_STRICT:-}'"
echo "Working directory: $(pwd)"

# The runner does not enforce required inputs, so the action checks itself.
if [ -z "${TARGET}" ]; then
  echo "::error title=Missing input::The 'path' input is required, for example path: .github/workflows"
  exit 1
fi

# Relaxed rules, with "on" allowed as a key because workflow files use it.
CONFIG='{extends: relaxed, rules: {truthy: {allowed-values: ["true", "false", "on"]}, line-length: {max: 160}}}'

REPORT_FILE=$(mktemp)
yamllint -f parsable -d "${CONFIG}" "${TARGET}" > "${REPORT_FILE}"
WARNINGS=$(grep -c '\[warning\]' "${REPORT_FILE}")
ERRORS=$(grep -c '\[error\]' "${REPORT_FILE}")

# Turn each problem into an annotation. Input line: file:line:col: [level] message
sed -nE 's/^([^:]+):([0-9]+):([0-9]+): \[(warning|error)\] (.*)$/::\4 file=\1,line=\2,col=\3::\5/p' "${REPORT_FILE}"

echo "yamllint found ${ERRORS} error(s) and ${WARNINGS} warning(s)"
echo "warnings=${WARNINGS}" >> "${GITHUB_OUTPUT}"
echo "errors=${ERRORS}" >> "${GITHUB_OUTPUT}"

if [ "${ERRORS}" -gt 0 ]; then
  exit 1
fi
if [ "${STRICT}" = "true" ] && [ "${WARNINGS}" -gt 0 ]; then
  exit 1
fi
exit 0
