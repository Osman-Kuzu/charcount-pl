use strict;
use warnings;

use Encode qw(decode FB_CROAK);

binmode STDOUT, ':raw';
binmode STDERR, ':raw';

sub count_chars {
    my ($path) = @_;

    open my $fh, '<:raw', $path or die "cannot read '$path': $!\n";
    local $/;
    my $bytes = <$fh> // q{};
    close $fh or die "cannot close '$path': $!\n";

    my $text;
    eval {
        $text = decode('UTF-8', $bytes, FB_CROAK);
        1;
    } or die "invalid UTF-8 in '$path'\n";

    substr($text, 0, 1, q{}) if substr($text, 0, 1) eq "\x{FEFF}";
    return length($text);
}

sub main {
    if (!@ARGV) {
        print STDERR "Usage: perl charcount-pl.pl <file>...\n";
        return 2;
    }

    for my $path (@ARGV) {
        my $count = eval { count_chars($path) };
        if (!defined $count) {
            my $error = $@ || "could not read '$path'\n";
            print STDERR $error;
            return 1;
        }
        print "$path $count\n" or return 1;
    }

    return 0;
}

exit main();
