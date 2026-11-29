;; -*- no-byte-compile: t; -*-
;;; completion/vertico/packages.el

(package! vertico :pin "9ab32eb91b55a07ab5c72d53578f3970a265fe95")

(package! orderless :pin "4ca773f20884ce49d142bd9f45da067edb415473")

(package! consult :pin "a64569f377b8bc0f62e1d2ae0f3ee48ba4a7cc1c")
(package! consult-dir :pin "1497b46d6f48da2d884296a1297e5ace1e050eb5")
(when (modulep! :checkers syntax -flymake)
  (package! consult-flycheck :pin "087454a31b51ec007365f8e92a04e69409f294d3"))
(package! embark :pin "87e53827cf6659dcc4ac4e54be9af34aeca44f6e")
(package! embark-consult :pin "87e53827cf6659dcc4ac4e54be9af34aeca44f6e")

(package! marginalia :pin "381af583d2530796b9955ff2fe0cba3ad3119943")

(package! wgrep :pin "49f09ab9b706d2312cab1199e1eeb1bcd3f27f6f")

(when (modulep! +icons)
  (package! nerd-icons-completion :pin "a0ac2f84a83cc2fe003d7b265b49fcb6e0e8c1f6"))

(when (modulep! +childframe)
  (package! vertico-posframe
    :recipe (:host github :repo "tumashu/vertico-posframe")
    :pin "bc0d9caf16ecf48605a3f156b8cc559c51959b15"))

(when (modulep! :editor snippets)
  (package! consult-yasnippet :pin "89e39887c87e25d18861216a4d72e5d174f13751"))
