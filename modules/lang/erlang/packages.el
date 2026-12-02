;; -*- no-byte-compile: t; -*-
;;; lang/erlang/packages.el

(package! erlang :pin "85cc870c5852e9d0ca2da1e951fe04c49873aa1d")

(when (and (modulep! +tree-sitter) (treesit-available-p))
  (package! erlang-ts :pin "4e9095be49630dc279c70033245a7e1051614f92"))
