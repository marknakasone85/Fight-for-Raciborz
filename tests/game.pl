#!/usr/bin/perl
# Runs the game with a time limit and passes on what it says. Stops at once if a script doesn't load, instead of waiting.
#   tests/game.pl SECONDS godot arguments...
use strict;
$| = 1;
my $limit = shift @ARGV;
my $pid = open(my $out, "-|") // die "can't start: $!";
if ($pid == 0) { open(STDERR, ">&STDOUT"); exec("godot", @ARGV) or exit 127; }
$SIG{ALRM} = sub { print "ERROR: out of time after $limit s\n"; kill "TERM", $pid; exit 1; };
$SIG{TERM} = $SIG{INT} = sub { kill "TERM", $pid; exit 1; };
alarm $limit;
while (my $line = <$out>) {
	print $line;
	if ($line =~ /Compile Error|Failed to load script/) { alarm 0; kill "TERM", $pid; exit 1; }
}
