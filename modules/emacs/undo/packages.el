;; -*- no-byte-compile: t; -*-
;;; emacs/undo/packages.el

(if (modulep! +tree)
    (package! undo-tree :pin "d8f72bbe7d3c3a2808986febd3bb1a46d4da7f51")
  (package! undo-fu
    :recipe (:host github :repo "emacsmirror/undo-fu")
    :pin "005ce713932d46f305cfe36e8ae7aaa96aa63e66")
  (package! undo-fu-session
    :recipe (:host github :repo "emacsmirror/undo-fu-session")
    :pin "92d733a5b162a70c572fac17b9f9e872426df547")
  (package! vundo :pin "8f40577aa6c726489a7dc47a98689d7e53d5f967"))
