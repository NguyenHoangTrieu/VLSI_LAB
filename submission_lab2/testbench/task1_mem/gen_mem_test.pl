#!/usr/bin/env perl
# Same job as gen_mem_test.py, in Perl. Reads the .csv export of the spreadsheet.
# Usage:  perl scripts/gen_mem_test.pl [spreadsheet.csv] [output.sv]
use strict;
use warnings;
use File::Basename;
use File::Spec;

my $base = dirname(dirname(File::Spec->rel2abs($0)));
my $src  = @ARGV > 0 ? $ARGV[0] : "$base/testdata/mem_test_data.csv";
my $dst  = @ARGV > 1 ? $ARGV[1] : "$base/include/mem_test_cases.sv";

open(my $in, '<', $src) or die "cannot open $src: $!\n";
my @out;
while (my $line = <$in>) {
    $line =~ s/[\r\n]+$//;
    my @cell = map { s/^[\s"]+|[\s"]+$//g; $_ } split(/,/, $line, -1);
    push @cell, '' while @cell < 4;
    my ($id, $wr, $addr, $data) = @cell;
    next unless $id =~ /^\d+$/ && $wr ne '';      # header or empty line
    die "line $. (ID $id): Addr/Data is not hex\n"
        unless $addr =~ /^[0-9a-fA-F]+$/ && $data =~ /^[0-9a-fA-F]+$/;
    die "line $. (ID $id): value out of range\n"
        unless $wr =~ /^[01]$/ && hex($addr) <= 7 && hex($data) <= 0xFF;
    push @out, sprintf("// \@ID=%d\n%s(.addr(3'h%x),.data(8'h%02x));\n",
                       $id, $wr eq '1' ? 'mem_write' : 'mem_read', hex($addr), hex($data));
}
close($in);
die "no test case found in $src\n" unless @out;

open(my $fh, '>', $dst) or die "cannot write $dst: $!\n";
print $fh "// Generated from the test spreadsheet by gen_mem_test - do not edit\n", @out;
close($fh);
printf "%s: %d test cases\n", $dst, scalar @out;
