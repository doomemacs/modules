;; -*- no-byte-compile: t; -*-
;;; term/ghostel/packages.el

(package! ghostel
  :recipe (:host github :repo "dakra/ghostel")
  :pin "71f17de750e52e89f2182937c60f02096f4858ac")

(when (modulep! :editor evil +everywhere)
  (package! evil-ghostel
    :recipe (:host github :repo "dakra/ghostel"
             :files ("extensions/evil-ghostel/*.el"))
    :pin "71f17de750e52e89f2182937c60f02096f4858ac"))
