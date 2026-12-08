#!/bin/bash

# Handle command-line arguments
source $KDBTESTS/flagparse.sh

#Set up the test env with data
#path to test directory
testpath=${KDBTESTS}/schemas

#the suite writes its own HDB: the Starter Pack's sample HDB has partitions without the suite's tables.
#Only these two folders of the suite are removed: the run stops here if KDBTESTS is not set
rm -rf -- "${KDBTESTS:?}/schemas/temphdb" "${KDBTESTS:?}/schemas/tempwdb"; mkdir -p "${testpath}/temphdb"

#start procs
${TORQHOME}/torq.sh start discovery1 rdb1 stp1 hdb1 wdb1 -csv ${testpath}/process.csv
${TORQHOME}/torq.sh summary -csv ${testpath}/process.csv

#Start test proc
/usr/bin/rlwrap q ${TORQHOME}/torq.q \
	-proctype test -procname test1 \
	-load ${KDBTESTS}/helperfunctions.q ${testpath}/settings.q ${testpath}/insertdata.q     \
	-procfile ${testpath}/process.csv -quiet

${TORQHOME}/torq.sh stop all -csv ${testpath}/process.csv
#wait until they have stopped (10 seconds at most): torq.sh start skips a process that is still running
for i in $(seq 50); do ${TORQHOME}/torq.sh summary -csv ${testpath}/process.csv | grep -q " up " || break; sleep 0.2; done

# Do the tests
#start procs
${TORQHOME}/torq.sh start discovery1 rdb1 stp1 hdb1 wdb1 -csv ${testpath}/process.csv

#Start test proc
/usr/bin/rlwrap q ${TORQHOME}/torq.q \
	-proctype test -procname test1 \
	-test ${testpath} \
	-load ${KDBTESTS}/helperfunctions.q ${testpath}/settings.q     \
	-procfile ${testpath}/process.csv -debug

#Shut down procs
${TORQHOME}/torq.sh stop all -csv ${testpath}/process.csv

#Remove the HDB and WDB data the suite wrote
rm -rf -- "${KDBTESTS:?}/schemas/temphdb" "${KDBTESTS:?}/schemas/tempwdb"
