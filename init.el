;;; init.el --- Touying + ox-typst tutorial Emacs config -*- lexical-binding: t; -*-
;;
;; Loaded by `clean-emacs' (i.e. `emacs -Q -l init.el') for the
;; "Diaporamas As-A-Code" course. Aucune config perso n'est touchée.
;;
;; Tu peux éditer ce fichier librement : relance `clean-emacs' pour
;; voir tes changements.


;;; ────────────────────────────────────────────────────────────────
;;;  Sane defaults
;;; ────────────────────────────────────────────────────────────────

(setq inhibit-startup-screen   t
      initial-scratch-message  nil
      ring-bell-function       'ignore
      make-backup-files        nil
      create-lockfiles         nil
      auto-save-default        nil
      use-short-answers        t)

(when (fboundp 'tool-bar-mode)   (tool-bar-mode -1))
(when (fboundp 'menu-bar-mode)   (menu-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

(electric-pair-mode 1)
(delete-selection-mode 1)
(global-display-line-numbers-mode 1)
(column-number-mode 1)
(show-paren-mode 1)

(prefer-coding-system 'utf-8)
(setq locale-coding-system 'utf-8)


;;; ────────────────────────────────────────────────────────────────
;;;  Org-mode — pretty by default
;;; ────────────────────────────────────────────────────────────────

(require 'org)

(setq org-startup-indented            t
      org-startup-folded              'showall
      org-hide-emphasis-markers       t        ; *bold* sans les *
      org-pretty-entities             t        ; \alpha → α
      org-src-fontify-natively        t        ; couleurs dans #+BEGIN_SRC
      org-src-tab-acts-natively       t
      org-src-preserve-indentation    t
      org-edit-src-content-indentation 0
      org-confirm-babel-evaluate      nil
      org-export-with-toc             nil
      org-export-with-section-numbers nil)

;; Wrap visuel — les slides sont des phrases, pas du code.
(add-hook 'org-mode-hook #'visual-line-mode)

;; electric-pair gêne plus qu'autre chose en org (=verbatim=, *gras*, ~code~).
(add-hook 'org-mode-hook (lambda () (electric-pair-local-mode -1)))


;;; ────────────────────────────────────────────────────────────────
;;;  ox-typst — exporteur Org → Typst
;;; ────────────────────────────────────────────────────────────────

(require 'ox-typst)
;;  C-c C-e y t  → exporter en .typ
;;  C-c C-e y p  → exporter en PDF
;;  C-c C-e y o  → exporter en PDF + ouvrir (dans Emacs grâce à pdf-tools)


;; ── pdf-tools : visualisation PDF native dans Emacs ────────────
;; `pdf-tools-install' active pdf-view-mode pour les .pdf et lance
;; epdfinfo. Le binaire est prébuilt par Nix donc aucune compilation
;; n'est nécessaire à la première utilisation.
;;
;; Le tout est protégé pour que ce fichier reste chargeable hors du
;; shell Nix (où pdf-tools n'est pas garanti).
(when (require 'pdf-tools nil 'noerror)
  ;; require explicite des sous-modules pour qu'`auto-mode-alist' trouve
  ;; `pdf-view-mode' et que `pdf-tools-install' ne tombe pas sur un
  ;; helper non chargé (selon les versions du package).
  (require 'pdf-view  nil 'noerror)
  (require 'pdf-occur nil 'noerror)
  (condition-case err
      (pdf-tools-install t)  ; t = no prompt si epdfinfo doit être (re)compilé
    (error
     (message "[init.el] pdf-tools install a échoué : %s — \
ouvre les PDF avec doc-view ou un viewer externe."
              (error-message-string err))))

  ;; Recharger automatiquement le buffer PDF quand le fichier change sur
  ;; disque (= quand on relance C-c C-e y p). Le cycle "édit → exporte →
  ;; voit le résultat" se fait sans toucher au buffer PDF.
  (add-hook 'pdf-view-mode-hook #'auto-revert-mode)

  ;; Forcer Org à ouvrir les PDF dans Emacs plutôt que dans un viewer
  ;; externe. Sans ça, `C-c C-e y o' délègue à `open' (macOS) ou
  ;; `xdg-open' (Linux) et la fenêtre PDF s'ouvre hors d'Emacs.
  (with-eval-after-load 'org
    (setq org-file-apps
          '((auto-mode      . emacs)
            (directory      . emacs)
            ("\\.pdf\\'"    . emacs)
            ("\\.x?html?\\'" . default)))))


;;; ────────────────────────────────────────────────────────────────
;;;  typst-ts-mode + tinymist (LSP) — édition .typ
;;; ────────────────────────────────────────────────────────────────
;;
;; Quand on ouvre un .typ on bascule en `typst-ts-mode' (tree-sitter,
;; coloration syntaxique riche) puis on connecte eglot à `tinymist' pour
;; l'autocomplétion, les erreurs en temps réel et la doc en survol.
;;
;; Tout est conditionnel : si typst-ts-mode ou tinymist manquent (par
;; exemple hors du shell Nix), on ne casse pas le chargement.

(when (require 'typst-ts-mode nil 'noerror)
  (add-to-list 'auto-mode-alist '("\\.typ\\'" . typst-ts-mode))

  (with-eval-after-load 'eglot
    ;; eglot ne connaît pas tinymist par défaut — on l'enregistre.
    (add-to-list 'eglot-server-programs
                 '((typst-ts-mode) . ("tinymist"))))

  (add-hook 'typst-ts-mode-hook
            (lambda ()
              (when (and (executable-find "tinymist")
                         (require 'eglot nil 'noerror))
                (eglot-ensure)))))


;; ── Patch ox-typst pour Touying ────────────────────────────────
;;
;; ox-typst (snapshot 2025-11-30) génère des appels de fonction
;;   #heading(level: N, ...)[Titre]
;; Touying lit `it.depth` sur chaque titre pour détecter les slides,
;; mais ces appels manuels n'exposent pas `.depth` — seule la syntaxe
;; native =/== le fait. Sans ce patch on tombe sur :
;;
;;   error: field "depth" in heading is not known at this point
;;
;; → on advise `org-typst-headline' pour émettre la syntaxe native.
;; Les labels sont conservés pour les cross-refs Org ([[*Titre]]).
;; À retirer dès qu'upstream émettra =/== par défaut.
;; cf. https://github.com/jmpunkt/ox-typst/issues

(with-eval-after-load 'ox-typst
  (defun my/org-typst-headline-touying (headline contents info)
    "Override de `org-typst-headline' émettant la syntaxe Typst =/==.
Nécessaire pour que Touying voie `.depth' sur chaque titre."
    (when-let* ((level (org-export-get-relative-level headline info))
                (title (org-export-data
                        (org-element-property :title headline) info))
                (label (org-typst--label nil headline info)))
      (concat
       (make-string level ?=) " " title "\n"
       (when (and label (not (string-empty-p label)))
         (concat label "\n"))
       contents)))

  (advice-add 'org-typst-headline
              :override #'my/org-typst-headline-touying))


;;; ────────────────────────────────────────────────────────────────
;;;  Helpers Touying — insertion rapide
;;; ────────────────────────────────────────────────────────────────

(defun touying/insert-pause ()
  "Insère une directive #+TYPST: #pause sur sa propre ligne."
  (interactive)
  (insert "#+TYPST: #pause\n"))

(defun touying/insert-slide (title)
  "Insère le squelette d'une nouvelle slide TITLE."
  (interactive "sTitre de la slide: ")
  (insert (format "** %s\n\n" title)))

(defun touying/insert-preamble ()
  "Insère le préambule Touying (thème metropolis)."
  (interactive)
  (insert
   "#+BEGIN_EXPORT typst\n"
   "#import \"@preview/touying:0.7.1\": *\n"
   "#import themes.metropolis: *\n\n"
   "#show: metropolis-theme.with(\n"
   "  aspect-ratio: \"16-9\",\n"
   "  config-info(\n"
   "    title: [Mon titre],\n"
   "    author: [Moi],\n"
   "    date: datetime.today(),\n"
   "  ),\n"
   ")\n"
   "#+END_EXPORT\n\n"))

(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c t i") #'touying/insert-preamble)
  (define-key org-mode-map (kbd "C-c t s") #'touying/insert-slide)
  (define-key org-mode-map (kbd "C-c t p") #'touying/insert-pause))


;;; ────────────────────────────────────────────────────────────────
;;;  Welcome buffer — affiché si aucun fichier n'est ouvert
;;; ────────────────────────────────────────────────────────────────

(defun touying/welcome ()
  "Affiche un mémo de démarrage."
  (let ((buf (get-buffer-create "*Touying*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert "
  ┌─ Diaporamas As-A-Code — Touying + ox-typst ─────────────────┐

    Emacs lancé en mode propre (-Q) avec ox-typst chargé.

    Export Org → PDF :
      C-c C-e y p       exporter en PDF
      C-c C-e y o       exporter en PDF + ouvrir dans Emacs
      C-c C-e y t       exporter en .typ seulement

    Dans le buffer PDF (pdf-tools, auto-revert activé) :
      n / p             page suivante / précédente
      SPC / S-SPC       scroll page
      W                 ajuster à la largeur
      (recompiler met à jour le buffer automatiquement)

    Édition de .typ (typst-ts-mode + tinymist via eglot) :
      M-.               aller à la définition
      M-?               références
      C-h .             doc au point
      C-c ! l           liste des erreurs (flymake)

    Helpers Touying (définis dans init.el) :
      C-c t i           insérer le préambule metropolis
      C-c t s           insérer une nouvelle slide
      C-c t p           insérer #+TYPST: #pause

    Pour démarrer :
      C-x C-f demo-ppt.org RET     ouvrir l'exemple
      C-x C-f pitch.org RET        créer ta propre présentation

    Compilation directe (depuis le shell, pas Emacs) :
      compile-demo                 produit demo-ppt.pdf

  └──────────────────────────────────────────────────────────────┘
"))
      (goto-char (point-min))
      (special-mode))
    (switch-to-buffer buf)))

(add-hook 'emacs-startup-hook
          (lambda ()
            ;; Si on a passé un fichier, le buffer courant aura un nom de
            ;; fichier. Sinon on est sur *scratch* — affichons l'aide.
            (unless (buffer-file-name)
              (touying/welcome))))

(message "[clean-emacs] Prêt. C-c C-e y o pour exporter en PDF.")
