# Test overrides, layered over the normal environment.
# BASE_SETENV is exported by run.sh before this is sourced.
# Test overrides, layered over the normal environment.
. "$BASE_SETENV"
export KDBTPLOG="${TESTTPLOG}"
export KDBHDB="${TESTHDB}"