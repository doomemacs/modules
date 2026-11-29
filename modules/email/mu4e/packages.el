;; -*- no-byte-compile: t; -*-
;;; email/mu4e/packages.el

(package! mu4e-compat
  :recipe (:host github :repo "tecosaur/mu4e-compat")
   :pin "a33345cb8ef83554f01510bbc8f5c7323713aa8d")
(when (modulep! +org)
  (package! org-msg :pin "c274cd4f5ffa24b185687a01b7004b9d6cabec6e"))
