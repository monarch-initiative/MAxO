#!/bin/sh
# Runs the full MAxO QC locally (same checks as the CI on GitHub).
# Needs Docker. Usage:
#   cd src/ontology
#   sh maxo-qc.sh

set -e

cd "$(dirname "$0")"

# run.sh needs a terminal. Without one (e.g. when an agent runs this),
# call the same ODK image directly.
run_odk() {
    if [ -t 0 ] && [ -t 1 ]; then
        sh run.sh "$@"
    else
        . ./run.sh.conf
        docker run --rm -v "$PWD/../../:/work" -w /work/src/ontology \
            -e ROBOT_JAVA_ARGS=-Xmx8G -e JAVA_OPTS=-Xmx8G \
            "obolibrary/odkfull:$ODK_TAG" "$@"
    fi
}

echo "Running tests..."
# The ODK QC, and a build of maxo.obo. -B reruns everything, even if nothing changed.
run_odk make IMP=false PAT=false MIR=false test maxo.obo -B

echo ""
echo "############################################################"
echo "########  MAXO QUALITY CONTROL: PASSED  ####################"
echo "############################################################"
