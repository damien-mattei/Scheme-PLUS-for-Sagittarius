#!r7rs
;; Translated from Scheme+ for Larceny (def-for-syntax.sls) for Sagittarius.
;; The procedures used by the macros of (Scheme+ def) at expansion time (meta in Chez).

(library (Scheme+ def-for-syntax)

  (export
	uses-symbol?)

  (import
	(only (rnrs)
	      begin car cdr define else eq? or pair? vector->list vector? ... _)
	(Scheme+ sagittarius-compat)
	(Scheme+ nfx)
	(Scheme+ return))

(define (uses-symbol? sym d)
    (cond ((eq? d sym) #t)
	  ((pair? d) (or (uses-symbol? sym (car d))
			 (uses-symbol? sym (cdr d))))
	  ((vector? d) (uses-symbol? sym (vector->list d)))
	  (else #f)))

) ; end library
