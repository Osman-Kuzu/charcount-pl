use strict;
use warnings;

use File::Temp qw(tempdir);
use FindBin qw($Bin);
use IPC::Open3;
use Symbol qw(gensym);
use Test::More tests => 22;

my $script = "$Bin/charcount-pl.pl";
my $dir = tempdir(CLEANUP => 1);

sub run_counter {
    my (@args) = @_;
    my $stderr_handle = gensym();
    my $pid = open3(undef, my $stdout_handle, $stderr_handle, $^X, $script, @args);
    my $stdout = do { local $/; <$stdout_handle> } // q{};
    my $stderr = do { local $/; <$stderr_handle> } // q{};
    waitpid($pid, 0);
    return ($? >> 8, $stdout, $stderr);
}

sub write_bytes {
    my ($name, $bytes) = @_;
    my $path = "$dir/$name";
    open my $fh, '>:raw', $path or die "cannot create $path: $!";
    print {$fh} $bytes or die "cannot write $path: $!";
    close $fh or die "cannot close $path: $!";
    return $path;
}

my $ascii = write_bytes('ascii.txt', "hello\nworld\n");
my ($exit, $out, $err) = run_counter($ascii);
is($exit, 0, 'ASCII file exits successfully');
is($out, "$ascii 12\n", 'counts known ASCII characters');
is($err, q{}, 'ASCII file writes no error');

my $empty = write_bytes('empty.txt', q{});
($exit, $out, $err) = run_counter($empty);
is($exit, 0, 'empty file exits successfully');
is($out, "$empty 0\n", 'empty file counts as zero characters');

my $unicode = write_bytes('unicode.txt', "café ☕\n");
($exit, $out, $err) = run_counter($unicode);
is($exit, 0, 'Unicode file exits successfully');
is($out, "$unicode 7\n", 'multibyte characters count as single characters');

my $crlf = write_bytes('crlf.txt', "one\r\ntwo\r\n");
($exit, $out, $err) = run_counter($crlf);
is($exit, 0, 'CRLF file exits successfully');
is($out, "$crlf 10\n", 'CRLF content is counted as written');

my $bom = write_bytes('bom.txt', "\xEF\xBB\xBFhello\n");
($exit, $out, $err) = run_counter($bom);
is($exit, 0, 'BOM file exits successfully');
is($out, "$bom 6\n", 'a leading UTF-8 BOM is stripped');

my $second = write_bytes('second.txt', 'ok');
($exit, $out, $err) = run_counter($ascii, $second);
is($exit, 0, 'multiple files exit successfully');
is($out, "$ascii 12\n$second 2\n", 'multiple files print in argument order');

($exit, $out, $err) = run_counter();
is($exit, 2, 'no arguments exit with status 2');
is($out, q{}, 'no arguments produce no standard output');
like($err, qr/Usage: perl charcount-pl\.pl <file>\.\.\./, 'no arguments print usage');

($exit, $out, $err) = run_counter("$dir/missing.txt");
is($exit, 1, 'unreadable file exits with status 1');
is($out, q{}, 'unreadable file produces no standard output');
like($err, qr/missing\.txt/, 'unreadable file reports its path');

my $invalid = write_bytes('invalid.txt', "valid\xFFtext");
($exit, $out, $err) = run_counter($invalid);
is($exit, 1, 'invalid UTF-8 exits with status 1');
is($out, q{}, 'invalid UTF-8 produces no standard output');
like($err, qr/invalid UTF-8/, 'invalid UTF-8 reports an error');
