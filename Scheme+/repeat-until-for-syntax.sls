#!r7rs
;; Translated from Scheme+ for Larceny (repeat-until-for-syntax.sls) for Sagittarius.
;; The procedures used by the macros of (Scheme+ repeat-until) at expansion time (meta in Chez).

(library (Scheme+ repeat-until-for-syntax)

  (export
	named?)

  (import
	(only (rnrs)
	      and define eq? identifier? ... _)
	(only (Scheme+ sagittarius-datum)
	      syntax->datum)
	(Scheme+ sagittarius-compat)
	(Scheme+ nfx))

(define (named? id name)
  (and (identifier? id) (eq? (syntax->datum id) name)))

) ; end library
