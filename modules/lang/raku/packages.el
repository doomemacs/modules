;; -*- no-byte-compile: t; -*-
;;; lang/raku/packages.el

(package! raku-mode :pin "4e6d5625bfc3ab2e09d3019ecaf3bfa59e4cc4e8")

(when (modulep! :checkers syntax -flymake)
  (package! flycheck-raku
    :recipe (:host github :repo "widefox/flycheck-raku")
    :pin "b1acccd6e9d9753022571ee96d18b8e9f3227c65"))
