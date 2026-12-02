;; -*- no-byte-compile: t; -*-
;;; lang/coq/packages.el

(package! proof-general
  :pin "f15e4bf82c596268949f0da16530f031edcefa0e"
  ;; REVIEW: Remove when ProofGeneral/PG#771 is fixed. Also see
  ;;   doomemacs/core#8169.
  :recipe (:build (:not autoloads)))
(package! company-coq :pin "1fc1d8f2d56e460b33c6d41a659488dce7b214f9")
