;; -*- no-byte-compile: t; -*-
;;; checkers/syntax/packages.el

(unless (modulep! +flymake)
  (package! flycheck :pin "246857406d3f1b95fe96b8822928599b0295acca")
  (package! flycheck-popup-tip :pin "79a70cf1f3b7b8db4eeb7cec01f6dedc0a38cabb")
  (when (modulep! +childframe)
    (package! flycheck-posframe :pin "aeccb14e90ba25f45e1919b776777fc6ec95e251")))

(when (modulep! +flymake)
  (package! flymake :pin "152736dcb8db52401fac5cc433ee89d258d014c2")
  (package! flymake-popon
    :recipe (:host github :repo "doomelpa/flymake-popon")
    :pin "99ea813346f3edef7220d8f4faeed2ec69af6060"))
