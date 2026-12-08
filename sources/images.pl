#!/usr/bin/perl
# Icône (256x256) et bannière (1280x320) du mod Black GSX-R : peinture noire brillante, un reflet
# clair qui suit une courbe de carénage, liseré bleu Suzuki. PNG écrits avec Compress::Zlib seul.
#   perl sources/images.pl    -> archive/icone.png, archive/banniere.png
use strict; use warnings;
use Compress::Zlib qw(compress crc32);
use File::Basename qw(dirname);

my $dest = dirname(__FILE__) . '/../archive';

sub png {
    my ($f, $w, $h, $px) = @_;
    my $raw = join '', map { "\0" . substr($px, $_ * $w * 3, $w * 3) } 0 .. $h - 1;
    my $chunk = sub { my ($t, $d) = @_; pack('N', length $d) . $t . $d . pack('N', crc32($t . $d)) };
    open my $fh, '>:raw', $f or die "$f : $!\n";
    print $fh "\x89PNG\r\n\x1a\n", $chunk->('IHDR', pack('NNCCCCC', $w, $h, 8, 2, 0, 0, 0)),
        $chunk->('IDAT', compress($raw, 9)), $chunk->('IEND', '');
    close $fh;
    printf "%s : %dx%d, %d octets\n", $f, $w, $h, -s $f;
}
sub clamp { $_[0] < 0 ? 0 : $_[0] > 255 ? 255 : int $_[0] }

# u, v dans [0,1] ; la courbe du carénage est y = c(u), le corps noir est en dessous.
sub image {
    my ($w, $h, $c) = @_;
    my $px = '';
    for my $y (0 .. $h - 1) {
        for my $x (0 .. $w - 1) {
            my ($u, $v) = ($x / ($w - 1), $y / ($h - 1));
            my $bord = $c->($u);
            my ($r, $g, $b);
            if ($v < $bord) {                                    # fond : gris très sombre
                my $t = 10 + 18 * $v;
                ($r, $g, $b) = ($t, $t, $t + 4);
            } else {                                             # carénage #141414
                my $d = $v - $bord;
                my $reflet = exp(-(($d - 0.10) ** 2) / 0.0012) * (0.35 + 0.65 * sin(3.14159 * $u));
                my $l = 20 + 150 * $reflet - 10 * $d;
                ($r, $g, $b) = ($l, $l, $l + 3);
                if ($d < 0.025) { ($r, $g, $b) = (20, 60, 170) }   # liseré bleu
            }
            $px .= pack('C3', clamp($r), clamp($g), clamp($b));
        }
    }
    return $px;
}

png("$dest/icone.png", 256, 256, image(256, 256, sub { 0.62 - 0.30 * sin(1.7 * $_[0]) }));
png("$dest/banniere.png", 1280, 320, image(1280, 320, sub { 0.55 - 0.25 * sin(3.14159 * $_[0]) }));
