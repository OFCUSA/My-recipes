#!/usr/bin/perl
# Builds view/data.json for the public view-only page from a downloaded copy
# of the private recipe storage.
# usage: perl view-data.pl <downloaded storage folder> <view folder>
# Also writes <downloaded storage folder>/needed.txt: the storage paths of the photos the recipes use.
use strict; use warnings;
use JSON::PP;
my ($src,$out)=@ARGV; die "usage: view-data.pl SRC VIEW\n" unless $src && $out;
my $J=JSON::PP->new->utf8->canonical;
sub rd{my $f=shift;open my $h,"<:raw",$f or die "$f: $!";local $/;my $t=<$h>;close $h;$J->decode($t)}

my %ph; # photo id -> storage path
open my $pl,"<","$src/photo-paths.txt" or die "photo-paths.txt: $!";
while(<$pl>){chomp;s/\r$//;next unless m{^photos/([^/.]+)\.(\w+)$};$ph{$1}=$_}
close $pl;

my @rec;
opendir my $d,"$src/recipes" or die "recipes: $!";
for my $f (sort grep {/\.json$/} readdir $d){
  my $r=rd("$src/recipes/$f");
  ($r->{id})=$f=~/^(.+)\.json$/ unless $r->{id};
  push @rec,$r;
}
closedir $d;
@rec=sort {lc($a->{title}//"") cmp lc($b->{title}//"")} @rec;

my %ids=map {$_->{id}=>1} @rec;
my (%photos,%need);
for my $r (@rec){
  my @keep;
  for my $p (@{$r->{photos}||[]}){
    my $path=$ph{$p->{id}} or next;   # a photo that is not in the storage is left out
    my ($file)=$path=~m{^photos/(.+)$};
    $photos{$p->{id}}=$file;$need{$path}=1;push @keep,{id=>$p->{id}};
  }
  $r->{photos}=\@keep;
}

my $cats=-e "$src/categories.json"?(rd("$src/categories.json")->{list}||[]):[];
my %tr;
for my $l (qw(en it es)){
  next unless -e "$src/translations/$l.json";
  my $m=rd("$src/translations/$l.json");
  for my $k (keys %$m){$tr{$k}=$m->{$k} if $ids{$m->{$k}{rid}//""}}
}

open my $o,">:raw","$out/data.json" or die "data.json: $!";
print $o $J->encode({categories=>$cats,recipes=>\@rec,photos=>\%photos,translations=>\%tr});
close $o;
open my $n,">","$src/needed.txt" or die $!;
print $n "$_\n" for sort keys %need;
close $n;
printf "%d recipes, %d photos, %d translations\n",scalar @rec,scalar keys %photos,scalar keys %tr;
