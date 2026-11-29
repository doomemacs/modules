;; -*- no-byte-compile: t; -*-
;;; completion/ivy/packages.el

(package! swiper :pin "7b267e29cd47b2036eafbc212683a721bd2b7dd0")
(package! ivy)
(package! ivy-avy)
(package! counsel)

(package! amx :pin "5b3aa1aae84f4a225cb8d26ab79a32f97693f023")
(package! counsel-projectile :pin "283352a5bd6d7df9f69974000323123845f894bb")
(package! ivy-rich :pin "aff9b6bd53e0fdcf350ab83c90e64e651b47dba4")
(package! wgrep :pin "49f09ab9b706d2312cab1199e1eeb1bcd3f27f6f")

(if (modulep! +prescient)
    (package! ivy-prescient :pin "a380704dbdd9e18844432561214654d844186d8f")
  (when (modulep! +fuzzy)
    (package! flx :pin "be738f439fa779c5a5def44569202d2d7c6b0547")))

(when (modulep! +childframe)
  (package! ivy-posframe :pin "ede7b2121f176ab543ce6b73fd96e3eafd6d1505"))

(when (modulep! +icons)
  (package! nerd-icons-ivy-rich :pin "5e48ac70294b3f78bf966bb30448130396daa937"))
