#!r7rs
;; Translated from Scheme+ for Larceny (condx-for-syntax.sls) for Sagittarius.
;; The procedures used by the macros of (Scheme+ condx) at expansion time (meta in Chez).

(library (Scheme+ condx-for-syntax)

  (export
	named?)

  (import
	(only (rnrs)
	      and define eq? identifier? ... _)
	(only (Scheme+ sagittarius-datum)
	      syntax->datum)
	(Scheme+ sagittarius-compat))

(define (named? id name)
  (and (identifier? id) (eq? (syntax->datum id) name)))

) ; end library
