;; -*- no-byte-compile: t; -*-
;;; lang/ocaml/packages.el

(package! tuareg :pin "696fdc59e3a35cc44cd1c2d0607d782e0f0c9e71")
(package! opam-switch-mode :pin "1069e56a662f23ea09d4e05611bdedeb99257012")
(package! ocp-indent :pin "573616ab0898b98632f7e1a69c9993db54acf505")
(package! dune
  :recipe (:host github :repo "emacsmirror/dune")
  :pin "deb6ac2281bbe81c35acec0b8f78b0f57694c25b")

(unless (modulep! +lsp)
  (package! merlin :pin "dcd3006a152bae1812101816944b59167e4adad3")
  (package! merlin-eldoc :pin "bf8edc63d85b35e4def352fa7ce4ea39f43e1fd8")
  (package! merlin-company :pin "dcd3006a152bae1812101816944b59167e4adad3")
  (when (modulep! :checkers syntax -flymake)
    (package! flycheck-ocaml :pin "e302792ba72ad57b262e1ab79799960d49a4278d")))

(when (modulep! :tools eval)
  (package! utop :pin "9abebebc0de224638b0510263b9ed2992c96c72c"))
