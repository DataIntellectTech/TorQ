#!/bin/bash

# Handle command-line arguments
source $KDBTESTS/flagparse.sh

# Path to test directory
testpath=${KDBTESTS}/timer

# Start test proc - the timer needs no other processes
${RLWRAP} q ${TORQHOME}/torq.q \
  -proctype test -procname test1 \
  -test ${testpath} \
  -testresults ${KDBTESTS}/timer/results/ \
  -runtime $run \
  $debug $stop $write $quiet
  