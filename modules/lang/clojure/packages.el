;; -*- no-byte-compile: t; -*-
;;; lang/clojure/packages.el

;; HACK: Fix doomemacs/core#5577. Paredit is a cider dependency. We install
;;   paredit ourselves to get it from emacsmirror, because the original upstream
;;   is a custom git server with shallow clones disabled.
(package! paredit
  :recipe (:host github :repo "emacsmirror/paredit")
  :pin "af075775af91f2dbc63b915d762b4aec092946c4")

;; HACK: Forward declare these clj-refactor/cider deps so that their deps are
;;   byte-compiled first.
(package! parseclj :pin "249079da5c2655a8e503b33280c1ab1341e72de2")
(package! parseedn :pin "6ab98d33ae175f28e4bbf1df874030e1ff7b7add")

;;; Core packages
(package! clojure-mode :pin "065f8489c0cea7532982c8f0b63f3ed64f1837c0")
(when (and (modulep! +tree-sitter)
           (treesit-available-p)
           (> emacs-major-version 29))  ; requires 30+
  (package! clojure-ts-mode :pin "88f3404d702bac7cef7ad995cc10baedea1559d7"))
(package! clj-refactor :pin "ead38a9757321a3ab6892709dc77dd01f3c3e533")
(package! cider :pin "ca81045c50637d567c4daa10106a9927f8869355")
(when (modulep! :checkers syntax -flymake)
  (package! flycheck-clj-kondo :pin "414a3ead1faefb234d658fd8a8ba121c95b71de2"))
(package! jet :pin "c9a92675efd802f37df5e3eab7858dbbeced6ea4")
(package! neil
  :recipe (:host github :repo "babashka/neil" :files ("*.el"))
  :pin "7661200e98b9380db8092ce7f614c5dcb63e10bf")
