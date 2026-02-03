{ pkgs ? import <nixpkgs> {} }:

pkgs.stdenv.mkDerivation rec {
  pname = "GTgraph";
  version = "1.0"; # Or whatever version you prefer

  src = pkgs.fetchFromGitHub {
    owner = "Bader-Research";
    repo = "GTgraph";
    rev = "master";
    sha256 = "sha256-x4wMdS3suATJvOCzTjhUxSzqef45SK7/CMbC+p3loXg="; 
  };

  
  buildPhase = ''
  sed -i 's/CC = icc/CC = gcc/' Makefile.var
  make CFLAGS="-Wno-error=implicit-function-declaration -fcommon"
  '';
  
  installPhase = ''
    mkdir -p $out/bin
    mv SSCA2/GTgraph-ssca2 $out/bin/
    mv R-MAT/GTgraph-rmat $out/bin/
    mv random/GTgraph-random $out/bin/
  '';
    meta = with pkgs.lib; {
    description = "A suite of synthetic graph generators";
    homepage = "https://github.com/Bader-Research/GTgraph";
    platforms = platforms.linux;
  };
}
