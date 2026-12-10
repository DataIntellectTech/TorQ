#!/bin/bash
source $KDBTESTS/flagparse.sh
testpath=${KDBTESTS}/html
${RLWRAP} q ${TORQHOME}/torq.q \
  -proctype test -procname test1 \
  -test ${testpath} \
  -testresults ${KDBTESTS}/html/results/ \
  -runtime $run \
  $debug $stop $write $quiet
