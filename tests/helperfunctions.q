startorstopproc:{[startorstop;procname;processcsv] 
	.proc.sys getenv[`TORQHOME],"/torq.sh ",startorstop," ",procname," -csv ",processcsv
	};

// The pids of this user's processes whose command line matches the pattern (the user by id, as USER is not always
// set). The process is found by TorQ's own arguments, not by the name of its executable, which is not always q (a
// wrapper script, or a binary under another name). The first character goes in brackets so that the pattern cannot
// match this pgrep command itself
procpids:{[pattern] @[system;"pgrep -u $(id -u) -f \"[",(1#pattern),"]",(1_pattern),"\"";()]};

deadproccheck:{[proctype;procname]
	0=count procpids "stackid ",getenv[`KDBBASEPORT]," -proctype ",proctype," -procname ",procname
	};

// Kill process dead with -9
kill9proc:{[proc] system "kill -9 "," " sv procpids "procname ",proc};

// Returns boolean true if process is alive
isalive:{[proc] 0<count procpids "procname ",proc};

// Have slightly more fluid handle opening mechanic - update: force it to open a new handle each time
gethandle:{[name] 
	.z.pc h:exec first w from .servers.SERVERS where procname=name;
	// close the old handle as well: .z.pc only marks it closed, and a process can run out of connections
	if[not null h;@[hclose;h;()]];
	exec first w from .servers.getservers[`procname;name;()!();1b;1b]
	};

// Wait up to 30 seconds for a process to accept a connection, and return its handle (null if it never did): a fixed
// sleep after starting several processes at once is not always long enough
waitforhandle:{[name] t:.z.p+0D00:00:30; while[(null h:gethandle name) and .z.p<t; system "sleep 0.5"]; h};

// Wait up to 30 seconds until a gateway has as many active connections to each server type as given (type!count)
waitforgateway:{[gwh;need] t:.z.p+0D00:00:30;
	while[(not all need<=0^(count each group gwh"exec servertype from .gw.servers where active")key need) and .z.p<t;
		system "sleep 0.5"];
	};
