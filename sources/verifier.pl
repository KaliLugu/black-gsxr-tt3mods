#!/usr/bin/perl
# Rejoue archive/lua/ptx.lua en Perl, ligne pour ligne (découpage en morceaux puis concaténation),
# sur les textures d'origine, et compare au résultat attendu.
#   perl verifier.pl ORIGINES ATTENDUS [RRGGBB]
#   ORIGINES, ATTENDUS : dossiers contenant WIN32/GRAPH/VEHICLES/SZK00n/TEXTURES/FAIRBODY_D.PTX
use strict; use warnings;
my ($orig, $att, $rgb) = @ARGV; die "usage: $0 origines attendus [RRGGBB]\n" unless $att;
$rgb //= '141414';
sub remplir {
    my ($d, $rgb) = @_;
    die "pas une texture RIFF PATX\n" unless substr($d, 0, 4) eq 'RIFF' && substr($d, 20, 4) eq 'PATX';
    die "seul le format DXT1 est géré\n" unless substr($d, 0x3c, 4) eq 'DXT1';
    my ($r, $g, $b) = map { hex } $rgb =~ /(..)(..)(..)/;
    my $c = (($r >> 3) << 11) | (($g >> 2) << 5) | ($b >> 3);
    my $bloc = pack('v v V', $c, $c, 0);
    my (@morceaux, $n); $n = 0; my $copie = 1;      # positions 1-based comme en Lua
    my $parcourir; $parcourir = sub { my ($p, $fin) = @_;
        while ($p + 8 <= $fin) {
            my ($id, $taille) = unpack('a4 V', substr($d, $p, 8));
            return unless $id =~ /^[A-Za-z0-9_ ]{4}$/;
            my $s = $p + 8;
            if ($id eq 'LIST') { $parcourir->($s + 4, $s + $taille) }
            elsif ($id eq 'Pixl') {
                push @morceaux, substr($d, $copie - 1, $s - $copie + 1);   # d:sub(copie, s)
                push @morceaux, $bloc x int($taille / 8);
                $copie = $s + $taille + 1; $n += int($taille / 8);
            }
            $p = $s + $taille;
        }
    };
    $parcourir->(12, length $d);
    die "aucun bloc de pixels trouvé\n" unless $n;
    push @morceaux, substr($d, $copie - 1);
    return (join('', @morceaux), $n);
}
my $ko = 0;
for my $m (map { "SZK00$_" } 1 .. 5) {
    my $f = "WIN32/GRAPH/VEHICLES/$m/TEXTURES/FAIRBODY_D.PTX";
    my $lire = sub { open my $h, '<:raw', $_[0] or die "$_[0] : $!\n"; local $/; <$h> };
    my ($t, $n) = remplir($lire->("$orig/$f"), $rgb);
    my $ok = $t eq $lire->("$att/$f");
    printf "%s : %d blocs, %s\n", $m, $n, $ok ? 'identique' : 'DIFFÉRENT'; $ko++ unless $ok;
}
exit($ko ? 1 : 0);
