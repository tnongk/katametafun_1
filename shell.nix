{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    ghostscript
    poppler-utils
    (texlive.combine {
      inherit (texlive)
        scheme-infraonly
        luatex
        pdftex
        context
        pdfcrop
        ;
    })
  ];
}
